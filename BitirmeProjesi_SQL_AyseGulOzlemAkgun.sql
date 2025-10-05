USE BitirmeProjesi_SQL2;
GO

-- =====================================
--   BİTİRME PROJESİ - ONLINE ALIŞVERİŞ PLATFORMU
--   Hazırlayan: Ayşegül Özlem Akgün
--   Tarih: 05.10.2025
-- =====================================

-------------------------------------------------------
--  RAPORLAR
-------------------------------------------------------

-- ⿡ En çok sipariş veren 5 müşteri
SELECT TOP 5 m.ad, m.soyad, COUNT(s.id) AS SiparisSayisi
FROM Musteri m
JOIN Siparis s ON m.id = s.musteri_id
GROUP BY m.ad, m.soyad
ORDER BY SiparisSayisi DESC;

-- ⿢ En çok satılan ürünler
SELECT TOP 5 u.ad, SUM(sd.adet) AS ToplamAdet
FROM Urun u
JOIN Siparis_Detay sd ON u.id = sd.urun_id
GROUP BY u.ad
ORDER BY ToplamAdet DESC;

-- ⿣ En yüksek ciroya sahip satıcılar
SELECT s.ad AS Satici, SUM(sd.adet * sd.fiyat) AS ToplamCiro
FROM Satici s
JOIN Urun u ON s.id = u.satici_id
JOIN Siparis_Detay sd ON u.id = sd.urun_id
GROUP BY s.ad
ORDER BY ToplamCiro DESC;

-- ⿤ Şehirlere göre müşteri sayısı
SELECT sehir, COUNT(*) AS MusteriSayisi
FROM Musteri
GROUP BY sehir
ORDER BY MusteriSayisi DESC;

-- ⿥ Kategori bazlı toplam satışlar
SELECT k.ad AS Kategori, SUM(sd.adet * sd.fiyat) AS ToplamSatis
FROM Kategori k
JOIN Urun u ON k.id = u.kategori_id
JOIN Siparis_Detay sd ON u.id = sd.urun_id
GROUP BY k.ad
ORDER BY ToplamSatis DESC;

-- ⿦ Aylara göre sipariş sayısı
SELECT FORMAT(tarih, 'yyyy-MM') AS Ay, COUNT(*) AS SiparisSayisi
FROM Siparis
GROUP BY FORMAT(tarih, 'yyyy-MM')
ORDER BY Ay;

-- ⿧ Siparişlerde müşteri + ürün + satıcı bilgisi
SELECT s.id AS SiparisID, m.ad + ' ' + m.soyad AS Musteri,
       u.ad AS Urun, sat.ad AS Satici, sd.adet, sd.fiyat
FROM Siparis s
JOIN Musteri m ON s.musteri_id = m.id
JOIN Siparis_Detay sd ON s.id = sd.siparis_id
JOIN Urun u ON sd.urun_id = u.id
JOIN Satici sat ON u.satici_id = sat.id;

-- ⿨ Hiç satılmamış ürünler
SELECT u.ad AS Urun
FROM Urun u
LEFT JOIN Siparis_Detay sd ON u.id = sd.urun_id
WHERE sd.id IS NULL;

-- ⿩ Hiç sipariş vermemiş müşteriler
SELECT m.ad, m.soyad
FROM Musteri m
LEFT JOIN Siparis s ON m.id = s.musteri_id
WHERE s.id IS NULL;

-- 🔟 En çok kazanç sağlayan ilk 3 kategori
SELECT TOP 3 k.ad AS Kategori, SUM(sd.adet * sd.fiyat) AS ToplamKazanc
FROM Kategori k
JOIN Urun u ON k.id = u.kategori_id
JOIN Siparis_Detay sd ON u.id = sd.urun_id
GROUP BY k.ad
ORDER BY ToplamKazanc DESC;

-- 1⿡ Ortalama sipariş tutarını geçen siparişler
SELECT id, musteri_id, toplam_tutar
FROM Siparis
WHERE toplam_tutar > (SELECT AVG(toplam_tutar) FROM Siparis);

-- 1⿢ En az bir kez elektronik ürün alan müşteriler
SELECT DISTINCT m.ad, m.soyad
FROM Musteri m
JOIN Siparis s ON m.id = s.musteri_id
JOIN Siparis_Detay sd ON s.id = sd.siparis_id
JOIN Urun u ON sd.urun_id = u.id
JOIN Kategori k ON u.kategori_id = k.id
WHERE k.ad LIKE '%elektronik%';