CREATE OR ALTER PROCEDURE sp_BosOdalariGetir
    @GirisTarihi DATE,
    @CikisTarihi DATE,
    @OdaTipiID INT = NULL
AS
BEGIN
    SET NOCOUNT ON;

    IF @GirisTarihi >= @CikisTarihi
        THROW 50010, N'Cikis tarihi giris tarihinden sonra olmalidir.', 1;

    SELECT
        O.OdaID,
        O.OdaNumarasi,
        O.Durum,
        OT.TipAdi,
        OT.Kapasite
    FROM Oda O
    INNER JOIN OdaTipi OT ON OT.OdaTipiID = O.OdaTipiID
    WHERE (@OdaTipiID IS NULL OR O.OdaTipiID = @OdaTipiID)
      AND NOT EXISTS
      (
          SELECT 1
          FROM Rezervasyon R
          WHERE R.OdaID = O.OdaID
            AND R.Durum <> N'Iptal'
            AND @GirisTarihi < R.CikisTarihi
            AND @CikisTarihi > R.GirisTarihi
      )
    ORDER BY O.OdaNumarasi;
END;
GO

CREATE OR ALTER PROCEDURE sp_KonaklamaToplamTutar
    @KonaklamaID INT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @Giris DATE, @Cikis DATE, @OdaTipiID INT;
    DECLARE @OdaTutari DECIMAL(12,2), @HizmetTutari DECIMAL(12,2);
    DECLARE @FiyatSatiri INT, @EslesenGunSayisi INT, @GeceSayisi INT;

    SELECT
        @Giris = CAST(K.GercekGirisTarihi AS DATE),
        @Cikis = CAST(COALESCE(K.GercekCikisTarihi, SYSDATETIME()) AS DATE),
        @OdaTipiID = O.OdaTipiID
    FROM Konaklama K
    INNER JOIN Rezervasyon R ON R.RezervasyonID = K.RezervasyonID
    INNER JOIN Oda O ON O.OdaID = R.OdaID
    WHERE K.KonaklamaID = @KonaklamaID;

    IF @Giris IS NULL
        THROW 50011, N'Konaklama kaydi bulunamadi.', 1;

    IF @Cikis <= @Giris
        THROW 50020, N'Konaklama icin en az bir gece gereklidir.', 1;

    SET @GeceSayisi = DATEDIFF(DAY, @Giris, @Cikis);

    IF @GeceSayisi > 366
        THROW 50021, N'366 gece siniri asildi.', 1;

    ;WITH Geceler AS
    (
        SELECT @Giris AS KonaklamaGunu
        UNION ALL
        SELECT DATEADD(DAY, 1, KonaklamaGunu)
        FROM Geceler
        WHERE DATEADD(DAY, 1, KonaklamaGunu) < @Cikis
    )
    SELECT
        @OdaTutari = SUM(SF.GecelikFiyat),
        @FiyatSatiri = COUNT(*),
        @EslesenGunSayisi = COUNT(DISTINCT G.KonaklamaGunu)
    FROM Geceler G
    INNER JOIN SezonFiyati SF
        ON SF.OdaTipiID = @OdaTipiID
       AND G.KonaklamaGunu >= SF.BaslangicTarihi
       AND G.KonaklamaGunu < SF.BitisTarihi
    OPTION (MAXRECURSION 366);

    IF @OdaTutari IS NULL OR @FiyatSatiri <> @GeceSayisi OR @EslesenGunSayisi <> @GeceSayisi
        THROW 50015, N'Bu tarihler icin sezon fiyati bulunamadi.', 1;

    SELECT @HizmetTutari = COALESCE(SUM(Adet * BirimFiyat), 0)
    FROM KonaklamaHizmeti
    WHERE KonaklamaID = @KonaklamaID;

    SELECT
        @KonaklamaID AS KonaklamaID,
        @OdaTutari AS OdaTutari,
        @HizmetTutari AS EkHizmetTutari,
        @OdaTutari + @HizmetTutari AS GenelToplam;
END;
GO

CREATE OR ALTER PROCEDURE sp_AylikDolulukVeGelirRaporu
    @Yil INT,
    @Ay INT
AS
BEGIN
    SET NOCOUNT ON;

    IF @Ay < 1 OR @Ay > 12
        THROW 50012, N'Ay 1 ile 12 arasinda olmalidir.', 1;

    DECLARE @Baslangic DATE = DATEFROMPARTS(@Yil, @Ay, 1);
    DECLARE @Bitis DATE = DATEADD(MONTH, 1, @Baslangic);
    DECLARE @ToplamOda INT = (SELECT COUNT(*) FROM Oda);
    DECLARE @GunSayisi INT = DAY(EOMONTH(@Baslangic));
    DECLARE @DoluOdaGecesi INT;
    DECLARE @Gelir DECIMAL(12,2);

    SELECT @DoluOdaGecesi = COALESCE(SUM(DATEDIFF(DAY,
        CASE WHEN R.GirisTarihi < @Baslangic THEN @Baslangic ELSE R.GirisTarihi END,
        CASE WHEN R.CikisTarihi > @Bitis THEN @Bitis ELSE R.CikisTarihi END)), 0)
    FROM Rezervasyon R
    WHERE R.Durum <> N'Iptal'
      AND R.GirisTarihi < @Bitis
      AND R.CikisTarihi > @Baslangic;

    SELECT @Gelir = COALESCE(SUM(Tutar), 0)
    FROM Odeme
    WHERE Durum = N'Odendi'
      AND OdemeTarihi >= @Baslangic
      AND OdemeTarihi < @Bitis;

    SELECT
        @Yil AS Yil,
        @Ay AS Ay,
        @ToplamOda AS ToplamOda,
        @DoluOdaGecesi AS DoluOdaGecesi,
        CAST(100.0 * @DoluOdaGecesi /
             NULLIF(@ToplamOda * @GunSayisi, 0) AS DECIMAL(5,2)) AS DolulukYuzdesi,
        @Gelir AS ToplamGelir;
END;
GO

CREATE OR ALTER PROCEDURE sp_CheckOutVeOdeme
    @KonaklamaID INT,
    @PersonelID INT,
    @Tutar DECIMAL(10,2),
    @OdemeYontemi NVARCHAR(30)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @OdaID INT, @TemizlikPersonelID INT;
    DECLARE @Giris DATE, @Cikis DATE, @OdaTipiID INT;
    DECLARE @Beklenen DECIMAL(12,2), @Hizmet DECIMAL(12,2);
    DECLARE @FiyatSatiri INT, @EslesenGunSayisi INT, @GeceSayisi INT;

    BEGIN TRY
        BEGIN TRANSACTION;

        SELECT
            @OdaID = R.OdaID,
            @OdaTipiID = O.OdaTipiID,
            @Giris = CAST(K.GercekGirisTarihi AS DATE),
            @Cikis = CAST(SYSDATETIME() AS DATE)
        FROM Konaklama K WITH (UPDLOCK, ROWLOCK)
        JOIN Rezervasyon R ON R.RezervasyonID = K.RezervasyonID
        JOIN Oda O ON O.OdaID = R.OdaID
        WHERE K.KonaklamaID = @KonaklamaID
          AND K.GercekCikisTarihi IS NULL
          AND K.Durum <> N'Tamamlandi';

        IF @OdaID IS NULL
            THROW 50013, N'Acik konaklama bulunamadi.', 1;

        IF @Cikis <= @Giris
            THROW 50016, N'Cikis tarihi giristen sonra olmali.', 1;

        IF @Tutar IS NULL OR @Tutar <= 0
            THROW 50014, N'Odeme tutari pozitif olmali.', 1;

        IF EXISTS (
            SELECT 1 FROM Odeme WITH (UPDLOCK, HOLDLOCK)
            WHERE KonaklamaID = @KonaklamaID AND Durum = N'Odendi'
        )
            THROW 50017, N'Bu konaklamanin odemesi zaten yapilmis.', 1;

        SET @GeceSayisi = DATEDIFF(DAY, @Giris, @Cikis);

        IF @GeceSayisi > 366
            THROW 50021, N'366 gece siniri asildi.', 1;

        ;WITH Geceler AS
        (
            SELECT @Giris AS Gun
            UNION ALL
            SELECT DATEADD(DAY, 1, Gun)
            FROM Geceler
            WHERE DATEADD(DAY, 1, Gun) < @Cikis
        )
        SELECT
            @Beklenen = SUM(S.GecelikFiyat),
            @FiyatSatiri = COUNT(*),
            @EslesenGunSayisi = COUNT(DISTINCT G.Gun)
        FROM Geceler G
        JOIN SezonFiyati S
            ON S.OdaTipiID = @OdaTipiID
           AND G.Gun >= S.BaslangicTarihi
           AND G.Gun < S.BitisTarihi
        OPTION (MAXRECURSION 366);

        IF @Beklenen IS NULL OR @FiyatSatiri <> @GeceSayisi OR @EslesenGunSayisi <> @GeceSayisi
            THROW 50015, N'Sezon fiyati bulunamadi.', 1;

        SELECT @Hizmet = COALESCE(SUM(Adet * BirimFiyat), 0)
        FROM KonaklamaHizmeti
        WHERE KonaklamaID = @KonaklamaID;

        IF @Tutar <> @Beklenen + @Hizmet
            THROW 50018, N'Odeme tutari hesaplanan toplamla uyusmuyor.', 1;

        SELECT TOP (1) @TemizlikPersonelID = PersonelID
        FROM Personel
        WHERE Gorev = N'Temizlik'
        ORDER BY PersonelID;

        IF @TemizlikPersonelID IS NULL
            THROW 50019, N'Temizlik personeli bulunamadi.', 1;

        UPDATE Konaklama
        SET GercekCikisTarihi = SYSDATETIME(),
            CheckOutPersonelID = @PersonelID,
            Durum = N'Tamamlandi'
        WHERE KonaklamaID = @KonaklamaID;

        INSERT INTO Odeme
            (KonaklamaID, PersonelID, Tutar, OdemeTarihi, OdemeYontemi, Durum)
        VALUES
            (@KonaklamaID, @PersonelID, @Tutar, SYSDATETIME(), @OdemeYontemi, N'Odendi');

        INSERT INTO TemizlikKaydi
            (OdaID, PersonelID, TemizlikTarihi, Durum, Aciklama)
        VALUES
            (@OdaID, @TemizlikPersonelID, SYSDATETIME(), N'Temizlik Bekliyor', N'Check-out sonrasi temizlik');

        COMMIT TRANSACTION;

        SELECT N'Check-out ve odeme tamamlandi.' AS Mesaj;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;
GO
DROP PROCEDURE IF EXISTS dbo.sp_TemizlikTamamla;
GO

CREATE PROCEDURE dbo.sp_TemizlikTamamla
    @OdaID INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        IF NOT EXISTS (SELECT 1 FROM Oda WITH (UPDLOCK, HOLDLOCK) WHERE OdaID = @OdaID)
            THROW 50030, N'Oda bulunamadi.', 1;

        IF EXISTS (
            SELECT 1
            FROM Konaklama K
            INNER JOIN Rezervasyon R ON R.RezervasyonID = K.RezervasyonID
            WHERE R.OdaID = @OdaID AND K.GercekCikisTarihi IS NULL
        )
            THROW 50031, N'Acik konaklama varken oda Bos yapilamaz.', 1;

        DECLARE @HedefID INT;

        SELECT TOP (1) @HedefID = TemizlikID
        FROM TemizlikKaydi WITH (UPDLOCK, ROWLOCK)
        WHERE OdaID = @OdaID AND Durum = N'Temizlik Bekliyor'
        ORDER BY TemizlikTarihi DESC, TemizlikID DESC;

        IF @HedefID IS NULL
            THROW 50032, N'Bekleyen temizlik kaydi bulunamadi.', 1;

        UPDATE TemizlikKaydi
        SET Durum = N'Tamamlandi'
        WHERE TemizlikID = @HedefID;

        UPDATE Oda
        SET Durum = N'Bos'
        WHERE OdaID = @OdaID;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;
GO