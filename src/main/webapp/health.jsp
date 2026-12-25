<%@ page contentType="text/plain; charset=UTF-8" pageEncoding="UTF-8" trimDirectiveWhitespaces="true" %>
<%@ page import="java.sql.*,util.DBUtil" %>
<% try(Connection c=DBUtil.getConnection();Statement s=c.createStatement();ResultSet r=s.executeQuery("SELECT 1")){if(r.next())out.print("OK");else response.setStatus(503);}catch(Exception e){response.setStatus(503);out.print("Database unavailable");} %>
