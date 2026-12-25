INSERT INTO persons (first_name,last_name,student_no,city,school,job,photo_file,grad_year,email)
SELECT 'Mezun', 'Örnek ' || n, 'DEMO-' || n,
       (ARRAY['Sakarya','Ankara','İstanbul','İzmir','Bursa','Eskişehir'])[1 + ((n-1)%6)],
       'Örnek yüksek lisans', (ARRAY['Yazılım','Eğitim','Finans','Tasarım','Veri analizi'])[1 + ((n-1)%5)],
       n || '.jpg', 2008 + ((n-1)/10), 'mezun' || n || '@example.invalid'
FROM generate_series(1,30) AS n;
INSERT INTO photos(title,file) VALUES ('2008 Mezuniyet','2008.png'),('2009 Mezuniyet','2009.png'),('2010 Mezuniyet','2010.png');
INSERT INTO videos(title,video_url) VALUES ('2008 Mezunlar Buluşması','uploads/videos/2008.mp4'),('2009 Mezunlar Buluşması','uploads/videos/2009.mp4'),('2010 Mezunlar Buluşması','uploads/videos/2010.mp4');
