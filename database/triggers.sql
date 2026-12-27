IF COL_LENGTH('dbo.Oda', 'Durum') IS NULL
    ALTER TABLE dbo.Oda ADD Durum NVARCHAR(30) NOT NULL
        CONSTRAINT DF_Oda_Durum DEFAULT N'Bos';
GO

CREATE TRIGGER dbo.TR_Rezervasyon_TarihKontrol
ON Rezervasyon
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS
    (
        SELECT 1
        FROM inserted I
        WHERE I.GirisTarihi >= I.CikisTarihi
    )
    BEGIN
        ROLLBACK TRANSACTION;
        THROW 50001, N'Cikis tarihi giris tarihinden sonra olmali', 1;
    END;

    IF EXISTS
    (
        SELECT 1
        FROM inserted I
        INNER JOIN Rezervasyon R WITH (UPDLOCK, HOLDLOCK)
            ON R.OdaID = I.OdaID
           AND R.RezervasyonID <> I.RezervasyonID
           AND I.GirisTarihi < R.CikisTarihi
           AND I.CikisTarihi > R.GirisTarihi
        WHERE I.Durum <> N'Iptal' AND R.Durum <> N'Iptal'
    )
    OR EXISTS
    (
        SELECT 1
        FROM inserted A
        INNER JOIN inserted B
            ON A.OdaID = B.OdaID
           AND A.RezervasyonID < B.RezervasyonID
           AND A.GirisTarihi < B.CikisTarihi
           AND A.CikisTarihi > B.GirisTarihi
        WHERE A.Durum <> N'Iptal' AND B.Durum <> N'Iptal'
    )
    BEGIN
        ROLLBACK TRANSACTION;
        THROW 50002, N'Bu oda secilen tarihlerde zaten rezerve edilmis.', 1;
    END;
END;
GO

CREATE TRIGGER dbo.TR_Konaklama_Kontrol
ON Konaklama
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS
    (
        SELECT 1 FROM inserted I
        INNER JOIN Rezervasyon R ON R.RezervasyonID = I.RezervasyonID
        WHERE R.Durum = N'Iptal'
           OR CAST(I.GercekGirisTarihi AS DATE) < R.GirisTarihi
           OR CAST(I.GercekGirisTarihi AS DATE) >= R.CikisTarihi
           OR (I.GercekCikisTarihi IS NOT NULL
               AND I.GercekCikisTarihi <= I.GercekGirisTarihi)
    )
    BEGIN
        ROLLBACK TRANSACTION;
        THROW 50003, N'Konaklama tarihi gecersiz veya rezervasyon iptal.', 1;
    END;

    IF EXISTS
    (
        SELECT 1 FROM inserted I
        JOIN Rezervasyon R ON R.RezervasyonID = I.RezervasyonID
        JOIN Konaklama K2 ON K2.KonaklamaID <> I.KonaklamaID
        JOIN Rezervasyon R2 ON R2.RezervasyonID = K2.RezervasyonID
        WHERE I.GercekCikisTarihi IS NULL
          AND K2.GercekCikisTarihi IS NULL
          AND R.OdaID = R2.OdaID
    )
    BEGIN
        ROLLBACK TRANSACTION;
        THROW 50004, N'Bu odada zaten acik konaklama var.', 1;
    END;

    ;WITH EtkilenenOdalar AS (
        SELECT DISTINCT R.OdaID
        FROM inserted I JOIN Rezervasyon R ON R.RezervasyonID = I.RezervasyonID
    )
    UPDATE O
       SET Durum = CASE WHEN EXISTS (
            SELECT 1 FROM Konaklama K
            JOIN Rezervasyon R ON R.RezervasyonID = K.RezervasyonID
            WHERE R.OdaID = O.OdaID AND K.GercekCikisTarihi IS NULL
       ) THEN N'Dolu' ELSE N'Temizlikte' END
    FROM Oda O JOIN EtkilenenOdalar E ON E.OdaID = O.OdaID;
END;
GO

CREATE TRIGGER dbo.TR_Rezervasyon_IslemLog
ON Rezervasyon
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO IslemLog (KullaniciID, TabloAdi, IslemTuru, EskiDeger, YeniDeger)
    SELECT
        NULL,
        N'Rezervasyon',
        CASE WHEN D.RezervasyonID IS NULL THEN N'INSERT' ELSE N'UPDATE' END,
        CASE WHEN D.RezervasyonID IS NULL THEN NULL
             ELSE CONCAT(N'OdaID=', D.OdaID, N'; MisafirID=', D.MisafirID,
                         N'; Durum=', D.Durum) END,
        CONCAT(N'OdaID=', I.OdaID, N'; MisafirID=', I.MisafirID,
               N'; Durum=', I.Durum)
    FROM inserted I
    LEFT JOIN deleted D ON D.RezervasyonID = I.RezervasyonID;
END;
GO