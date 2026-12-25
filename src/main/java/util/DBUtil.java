package util;

import java.sql.*;
import java.io.InputStream;
import java.nio.charset.StandardCharsets;
import java.security.*;
import java.util.Base64;
import javax.crypto.SecretKeyFactory;
import javax.crypto.spec.PBEKeySpec;

/** PostgreSQL JDBC bağlantısı, ilk kurulum ve parola doğrulama. */
public final class DBUtil {
    private static volatile boolean initialized;
    private DBUtil() {}
    private static String env(String key, String fallback) {
        String val = System.getenv(key);
        return val == null || val.trim().isEmpty() ? fallback : val;
    }
    private static Connection connect() throws Exception {
        Class.forName("org.postgresql.Driver");
        String url = env("JDBC_DATABASE_URL", "jdbc:postgresql://localhost:5432/mezun_portali");
        String user = env("DB_USER", "postgres");
        String pass = env("DB_PASSWORD", "");
        return DriverManager.getConnection(url, user, pass);
    }
    public static Connection getConnection() throws Exception {
        Connection c = connect();
        try { ensureSetup(c); return c; }
        catch(Exception e) { c.close(); throw e; }
    }
    private static synchronized void ensureSetup(Connection c) throws Exception {
        if (initialized) return;
        c.setAutoCommit(false);
        try {
            try (Statement st = c.createStatement()) {
                st.execute("SELECT pg_advisory_xact_lock(5222026)");
                st.execute("CREATE TABLE IF NOT EXISTS portal_setup (id INTEGER PRIMARY KEY, installed_at TIMESTAMPTZ DEFAULT NOW())");
                try(ResultSet rs = st.executeQuery("SELECT id FROM portal_setup WHERE id=1")) {
                    if (!rs.next()) {
                        // SQL dosyaları ilk dağıtımda boş bir veritabanına uygulanır.
                        runSql(c, "/sql/01_schema.sql");
                        runSql(c, "/sql/02_seed.sql");
                        st.executeUpdate("INSERT INTO portal_setup(id) VALUES (1)");
                    }
                }
                // Başlangıç profillerinin isteğe bağlı alanlarını bir kez tamamla.
                try(ResultSet rs = st.executeQuery("SELECT id FROM portal_setup WHERE id=2")) {
                    if (!rs.next()) {
                        runSql(c, "/sql/03_profile_details.sql");
                        st.executeUpdate("INSERT INTO portal_setup(id) VALUES (2)");
                    }
                }
            }
            createAccount(c, "admin", env("ADMIN_PASSWORD", ""), "ADMIN");
            createAccount(c, "demo", env("DEMO_PASSWORD", ""), "USER");
            c.commit();
            initialized = true;
        } catch(Exception e) { c.rollback(); throw e; }
        finally { c.setAutoCommit(true); }
    }
    private static void runSql(Connection c, String path) throws Exception {
        try(InputStream in = DBUtil.class.getResourceAsStream(path)) {
            if(in==null) throw new IllegalStateException("SQL kaynağı eksik");
            String sql = new String(in.readAllBytes(), StandardCharsets.UTF_8);
            try(Statement st = c.createStatement()) {
                for(String part : sql.split(";")) if (!part.trim().isEmpty()) st.execute(part);
            }
        }
    }
    private static void createAccount(Connection c, String user, String pass, String role) throws Exception {
        if(pass.length()<10) return;
        try(PreparedStatement ps=c.prepareStatement("INSERT INTO users(username,password,role) VALUES(?,?,?) ON CONFLICT(username) DO NOTHING")) {
            ps.setString(1,user); ps.setString(2,hashPassword(pass)); ps.setString(3,role); ps.executeUpdate();
        }
    }
    public static String hashPassword(String password) throws Exception {
        byte[] salt=new byte[16]; new SecureRandom().nextBytes(salt);
        byte[] hash=derive(password,salt,600000);
        return "pbkdf2$600000$"+Base64.getEncoder().encodeToString(salt)+"$"+Base64.getEncoder().encodeToString(hash);
    }
    private static byte[] derive(String pass, byte[] salt, int rounds) throws Exception {
        PBEKeySpec spec = new PBEKeySpec(pass.toCharArray(),salt,rounds,256);
        try { return SecretKeyFactory.getInstance("PBKDF2WithHmacSHA256").generateSecret(spec).getEncoded(); }
        finally { spec.clearPassword(); }
    }
    public static boolean checkPassword(String pass,String stored) {
        try {
            if(pass==null || stored==null || pass.length()>128) return false;
            String[] s=stored.split(java.util.regex.Pattern.quote("$"));
            if(s.length!=4 || !"pbkdf2".equals(s[0])) return false;
            int rounds=Integer.parseInt(s[1]);
            if(rounds!=600000) return false;
            return MessageDigest.isEqual(derive(pass,Base64.getDecoder().decode(s[2]),rounds),Base64.getDecoder().decode(s[3]));
        } catch(Exception e) { return false; }
    }
}
