IF EXISTS (SELECT 1 FROM Kullanici)
 OR EXISTS (SELECT 1 FROM OdaTipi)
 OR EXISTS (SELECT 1 FROM EkHizmet)
 OR EXISTS (SELECT 1 FROM SezonFiyati)
 OR EXISTS (SELECT 1 FROM Misafir)
 OR EXISTS (SELECT 1 FROM Personel)
 OR EXISTS (SELECT 1 FROM IslemLog)
 OR EXISTS (SELECT 1 FROM Oda)
 OR EXISTS (SELECT 1 FROM Rezervasyon)
 OR EXISTS (SELECT 1 FROM TemizlikKaydi)
 OR EXISTS (SELECT 1 FROM Konaklama)
 OR EXISTS (SELECT 1 FROM Odeme)
 OR EXISTS (SELECT 1 FROM KonaklamaHizmeti)
BEGIN
    THROW 50000, 'Tablolardan en az biri bos degil. Ornek veri dosyasi yalnizca bos veritabaninda bir kez calistirilmalidir.', 1;
END;
GO

INSERT INTO Kullanici (KullaniciAdi, Eposta, SifreHash, Rol, AktifMi)
VALUES
(N'Yunus', N'yunus8181@gmail.com', N'ornek_hash_1', N'Yonetici', 1),
(N'Esra', N'esra54sak@gmail.com', N'ornek_hash_2', N'Resepsiyon', 1),
(N'Özge', N'ozgehh37@gmail.com', N'ornek_hash_3', N'Resepsiyon', 1),
(N'Devrim', N'tilki33@gmail.com', N'ornek_hash_4', N'Misafir', 1),
(N'Furkan', N'seyfullah55@gmail.com', N'ornek_hash_5', N'Misafir', 1);

INSERT INTO OdaTipi (TipAdi, Aciklama, Kapasite)
VALUES
(N'Tek Kisilik', N'Tek kisilik oda', 1),
(N'Cift Kisilik', N'Iki kisilik oda', 2),
(N'Deluxe', N'Genis ve konforlu oda', 2),
(N'Aile Odasi', N'Aileler icin genis oda', 4);

INSERT INTO EkHizmet (HizmetAdi, Aciklama, BirimFiyat, AktifMi)
VALUES
(N'Kahvalti', N'Acik bufe kahvalti', 300.00, 1),
(N'Spa', N'Spa kullanim hizmeti', 1000.00, 1),
(N'Otopark', N'Gunluk otopark hizmeti', 100.00, 1),
(N'Havaalani Transferi', N'Tek yon transfer', 750.00, 1),
(N'Camasir', N'Camasir yikama hizmeti', 200.00, 1),
(N'Yüzme', N'Havuz kullanım hizmeti', 500.00, 1);

INSERT INTO SezonFiyati (OdaTipiID, SezonAdi, BaslangicTarihi, BitisTarihi, GecelikFiyat)
VALUES
(1, N'Dusuk Sezon', '20260101', '20260701', 2000.00),
(1, N'Yuksek Sezon', '20260701', '20270101', 2500.00),
(2, N'Dusuk Sezon', '20260101', '20260701', 2200.00),
(2, N'Yuksek Sezon', '20260701', '20270101', 2700.00),
(3, N'Dusuk Sezon', '20260101', '20260701', 3000.00),
(3, N'Yuksek Sezon', '20260701', '20270101', 3700.00),
(4, N'Dusuk Sezon', '20260101', '20260701', 3200.00),
(4, N'Yuksek Sezon', '20260701', '20270101', 3900.00);

INSERT INTO Misafir (Ad, Soyad, TCNo, Telefon, Eposta, KullaniciID)
VALUES
(N'Ayşe', N'Yılmaz', '00000000001', '05000000001', N'ayse1@ornek.com', 4),
(N'Ahmet', N'Demir', '00000000002', '05000000002', N'ahmet2@ornek.com', 5),
(N'Mehmet', N'Kaya', '00000000003', '05000000003', N'mehmet3@ornek.com', NULL),
(N'Zeynep', N'Çelik', '00000000004', '05000000004', N'zeynep4@ornek.com', NULL),
(N'Elif', N'Şahin', '00000000005', '05000000005', N'elif5@ornek.com', NULL),
(N'Fatma', N'Yıldız', '00000000006', '05000000006', N'fatma6@ornek.com', NULL),
(N'Ali', N'Arslan', '00000000007', '05000000007', N'ali7@ornek.com', NULL),
(N'Emine', N'Doğan', '00000000008', '05000000008', N'emine8@ornek.com', NULL),
(N'Mustafa', N'Kılıç', '00000000009', '05000000009', N'mustafa9@ornek.com', NULL),
(N'Esra', N'Aydın', '00000000010', '05000000010', N'esra10@ornek.com', NULL),
(N'Özge', N'Öztürk', '00000000011', '05000000011', N'ozge11@ornek.com', NULL),
(N'Hasan', N'Koç', '00000000012', '05000000012', N'hasan12@ornek.com', NULL),
(N'Merve', N'Kurt', '00000000013', '05000000013', N'merve13@ornek.com', NULL),
(N'Burak', N'Özdemir', '00000000014', '05000000014', N'burak14@ornek.com', NULL),
(N'Selin', N'Polat', '00000000015', '05000000015', N'selin15@ornek.com', NULL),
(N'Can', N'Aslan', '00000000016', '05000000016', N'can16@ornek.com', NULL),
(N'Deniz', N'Aksoy', '00000000017', '05000000017', N'deniz17@ornek.com', NULL),
(N'Ece', N'Güneş', '00000000018', '05000000018', N'ece18@ornek.com', NULL),
(N'Kerem', N'Bulut', '00000000019', '05000000019', N'kerem19@ornek.com', NULL),
(N'Buse', N'Erdoğan', '00000000020', '05000000020', N'buse20@ornek.com', NULL),
(N'Yusuf', N'Çetin', '00000000021', '05000000021', N'yusuf21@ornek.com', NULL),
(N'İrem', N'Kara', '00000000022', '05000000022', N'irem22@ornek.com', NULL),
(N'Onur', N'Yalçın', '00000000023', '05000000023', N'onur23@ornek.com', NULL),
(N'Gizem', N'Taş', '00000000024', '05000000024', N'gizem24@ornek.com', NULL),
(N'Emre', N'Avcı', '00000000025', '05000000025', N'emre25@ornek.com', NULL),
(N'Pınar', N'Eren', '00000000026', '05000000026', N'pinar26@ornek.com', NULL),
(N'Kaan', N'Kaplan', '00000000027', '05000000027', N'kaan27@ornek.com', NULL),
(N'Derya', N'Tekin', '00000000028', '05000000028', N'derya28@ornek.com', NULL),
(N'Oğuz', N'Korkmaz', '00000000029', '05000000029', N'oguz29@ornek.com', NULL),
(N'Nazlı', N'Yavuz', '00000000030', '05000000030', N'nazli30@ornek.com', NULL),
(N'Furkan', N'Özkan', '00000000031', '05000000031', N'furkan31@ornek.com', NULL),
(N'Sude', N'Güler', '00000000032', '05000000032', N'sude32@ornek.com', NULL),
(N'Berk', N'Acar', '00000000033', '05000000033', N'berk33@ornek.com', NULL),
(N'İlayda', N'Bozkurt', '00000000034', '05000000034', N'ilayda34@ornek.com', NULL),
(N'Murat', N'Keskin', '00000000035', '05000000035', N'murat35@ornek.com', NULL),
(N'Aslı', N'Karaca', '00000000036', '05000000036', N'asli36@ornek.com', NULL),
(N'Hakan', N'Çakır', '00000000037', '05000000037', N'hakan37@ornek.com', NULL),
(N'Ceren', N'Aktaş', '00000000038', '05000000038', N'ceren38@ornek.com', NULL),
(N'Serkan', N'Turan', '00000000039', '05000000039', N'serkan39@ornek.com', NULL),
(N'Beyza', N'Özer', '00000000040', '05000000040', N'beyza40@ornek.com', NULL),
(N'Umut', N'Köse', '00000000041', '05000000041', N'umut41@ornek.com', NULL),
(N'Rabia', N'Er', '00000000042', '05000000042', N'rabia42@ornek.com', NULL),
(N'Enes', N'Yücel', '00000000043', '05000000043', N'enes43@ornek.com', NULL),
(N'Gamze', N'Şimşek', '00000000044', '05000000044', N'gamze44@ornek.com', NULL),
(N'Tolga', N'Önal', '00000000045', '05000000045', N'tolga45@ornek.com', NULL),
(N'Nur', N'Altun', '00000000046', '05000000046', N'nur46@ornek.com', NULL),
(N'Barış', N'İnce', '00000000047', '05000000047', N'baris47@ornek.com', NULL),
(N'Yağmur', N'Öz', '00000000048', '05000000048', N'yagmur48@ornek.com', NULL),
(N'Samet', N'Uçar', '00000000049', '05000000049', N'samet49@ornek.com', NULL),
(N'Nilay', N'Gündüz', '00000000050', '05000000050', N'nilay50@ornek.com', NULL);

INSERT INTO Personel (Ad, Soyad, Telefon, Gorev, IseBaslamaTarihi, KullaniciID)
VALUES
(N'Esra', N'Safak', N'05220207001', N'Resepsiyon', '20230110', 2),
(N'Özge', N'Halimoglu', N'05408056002', N'Resepsiyon', '20260215', 3),
(N'Ali', N'Kaya', N'05452175103', N'Temizlik', '20230301', NULL),
(N'Deniz', N'Arslan', N'05040075504', N'Temizlik', '20230401', NULL),
(N'Mert', N'Celik', N'05532405685', N'Temizlik', '20250501', NULL),
(N'Azra', N'Yürek', N'05450716006', N'Mudur', '20220101', 1),
(N'Emre', N'Acar', N'05510274586', N'Teknik Servis', '20230601', NULL),
(N'Burcu', N'Polat', N'05573305457', N'Mutfak', '20250701', NULL),
(N'Kerem', N'Aslan', N'055594952409', N'Guvenlik', '20230801', NULL),
(N'Dila', N'Koc', N'0555730410', N'Temizlik', '20240901', NULL);

INSERT INTO Oda (OdaTipiID, OdaNumarasi, Durum)
VALUES
(1, '101', N'Bos'),
(2, '201', N'Bos'),
(3, '301', N'Bos'),
(4, '401', N'Bos'),
(1, '102', N'Bos'),
(2, '202', N'Bos'),
(3, '302', N'Bos'),
(4, '402', N'Bos'),
(1, '103', N'Bos'),
(2, '203', N'Bos'),
(3, '303', N'Bos'),
(4, '403', N'Bos'),
(1, '104', N'Bos'),
(2, '204', N'Bos'),
(3, '304', N'Bos'),
(4, '404', N'Bos'),
(1, '105', N'Bos'),
(2, '205', N'Bos'),
(3, '305', N'Bos'),
(4, '405', N'Bos');

;WITH RezervasyonSirasi AS
(
    SELECT 1 AS Sira
    UNION ALL SELECT Sira + 1 FROM RezervasyonSirasi WHERE Sira < 200
)
INSERT INTO Rezervasyon (MisafirID, OdaID, GirisTarihi, CikisTarihi, Durum)
SELECT
    ((Sira - 1) % 50) + 1,
    ((Sira - 1) / 10) + 1,
    DATEADD(DAY, ((Sira - 1) % 10) * 4, CONVERT(DATE, '20260101')),
    DATEADD(DAY, (((Sira - 1) % 10) * 4) + 3, CONVERT(DATE, '20260101')),
    N'Tamamlandi'
FROM RezervasyonSirasi
OPTION (MAXRECURSION 300);

INSERT INTO Konaklama
    (RezervasyonID, GercekGirisTarihi, GercekCikisTarihi, CheckInPersonelID, CheckOutPersonelID, Durum)
SELECT
    R.RezervasyonID,
    DATEADD(HOUR, 14, CAST(R.GirisTarihi AS DATETIME2)),
    DATEADD(HOUR, 11, CAST(R.CikisTarihi AS DATETIME2)),
    ((R.OdaID - 1) % 2) + 1,
    ((R.OdaID - 1) % 2) + 1,
    N'Tamamlandi'
FROM Rezervasyon R;

INSERT INTO KonaklamaHizmeti
(KonaklamaID, EkHizmetID, Adet, BirimFiyat, HizmetTarihi)
SELECT
    K.KonaklamaID,
    E.EkHizmetID,
    1,
    E.BirimFiyat,
    K.GercekGirisTarihi
FROM Konaklama K
CROSS JOIN EkHizmet E
WHERE E.HizmetAdi = N'Kahvalti';

INSERT INTO Odeme (KonaklamaID, PersonelID, Tutar, OdemeTarihi, OdemeYontemi, Durum)
SELECT
    K.KonaklamaID,
    K.CheckOutPersonelID,
    (S.GecelikFiyat * DATEDIFF(DAY, R.GirisTarihi, R.CikisTarihi))
    + E.BirimFiyat,
    K.GercekCikisTarihi,
    CASE
        WHEN K.KonaklamaID % 2 = 0 THEN N'Kredi Karti'
        ELSE N'Nakit'
    END,
    N'Odendi'
FROM Konaklama K
INNER JOIN Rezervasyon R
    ON K.RezervasyonID = R.RezervasyonID
INNER JOIN Oda O
    ON R.OdaID = O.OdaID
INNER JOIN SezonFiyati S
    ON O.OdaTipiID = S.OdaTipiID
    AND R.GirisTarihi >= S.BaslangicTarihi
    AND R.GirisTarihi < S.BitisTarihi
INNER JOIN EkHizmet E
    ON E.HizmetAdi = N'Kahvalti';

INSERT INTO TemizlikKaydi (OdaID, PersonelID, TemizlikTarihi, Durum, Aciklama)
SELECT
    R.OdaID,
    ((R.OdaID - 1) % 3) + 3,
    DATEADD(HOUR, 12, CAST(R.CikisTarihi AS DATETIME2)),
    N'Tamamlandi',
    N'Konaklama sonrasi rutin temizlik'
FROM Rezervasyon R;
GO