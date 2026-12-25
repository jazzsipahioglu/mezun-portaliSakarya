-- Kurgusal başlangıç profillerinde boş bırakılmış alanları tamamlar.
UPDATE persons AS p
SET gender = COALESCE(NULLIF(BTRIM(p.gender), ''), CASE WHEN s.n IN (2,4,6,8,10,12,14,16,18,20,21,23,25,29,30) THEN 'Kadın' ELSE 'Erkek' END),
    hobbies = COALESCE(NULLIF(BTRIM(p.hobbies), ''), (ARRAY['Kitap, Gezi','Spor, Teknoloji','Müzik, Sinema','Kitap, Müzik','Gezi, Spor','Sinema, Teknoloji'])[1 + ((s.n - 1) % 6)]),
    address = COALESCE(NULLIF(BTRIM(p.address), ''), 'Örnek Mahallesi, Kurgu Sokak No: ' || s.n || ' / ' || p.city),
    phone = COALESCE(NULLIF(BTRIM(p.phone), ''), '000 000 00 ' || LPAD(s.n::text, 2, '0')),
    website = COALESCE(NULLIF(BTRIM(p.website), ''), 'https://example.com'),
    facebook = COALESCE(NULLIF(BTRIM(p.facebook), ''), 'ornek_mezun_' || LPAD(s.n::text, 2, '0')),
    twitter = COALESCE(NULLIF(BTRIM(p.twitter), ''), 'ornek_mezun_' || LPAD(s.n::text, 2, '0')),
    map_url = COALESCE(NULLIF(BTRIM(p.map_url), ''), 'https://maps.google.com/?q=' || (ARRAY['Sakarya','Ankara','Istanbul','Izmir','Bursa','Eskisehir'])[1 + ((s.n - 1) % 6)])
FROM generate_series(1, 30) AS s(n)
WHERE p.user_id IS NULL
  AND p.student_no = 'DEMO-' || s.n
  AND p.photo_file = s.n || '.jpg';
