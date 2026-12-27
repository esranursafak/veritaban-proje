CREATE OR ALTER VIEW dbo.vw_BugununGirisCikisListesi
AS
    SELECT
        R.RezervasyonID,
        M.Ad + N' ' + M.Soyad AS MisafirAdi,
        M.Telefon,
        O.OdaNumarasi,
        R.GirisTarihi,
        R.CikisTarihi,
        CASE
            WHEN R.GirisTarihi = CAST(GETDATE() AS DATE) THEN N'Giris Yapacak'
            WHEN R.CikisTarihi = CAST(GETDATE() AS DATE) THEN N'Cikis Yapacak'
        END AS Islem
    FROM dbo.Rezervasyon R
    INNER JOIN dbo.Misafir M ON M.MisafirID = R.MisafirID
    INNER JOIN dbo.Oda O ON O.OdaID = R.OdaID
    WHERE R.Durum <> N'Iptal'
      AND (R.GirisTarihi = CAST(GETDATE() AS DATE)
           OR R.CikisTarihi = CAST(GETDATE() AS DATE));
GO

CREATE OR ALTER VIEW dbo.vw_OdaGuncelDurum
AS
    SELECT
        O.OdaID,
        O.OdaNumarasi,
        OT.TipAdi,
        O.Durum AS OdaDurum,
        TK.SonTemizlikTarihi
    FROM dbo.Oda O
    INNER JOIN dbo.OdaTipi OT ON OT.OdaTipiID = O.OdaTipiID
    OUTER APPLY
    (
        SELECT TOP (1) TemizlikTarihi AS SonTemizlikTarihi
        FROM dbo.TemizlikKaydi
        WHERE OdaID = O.OdaID
        ORDER BY TemizlikTarihi DESC, TemizlikID DESC
    ) TK;
GO