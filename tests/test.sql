
SELECT N'Oda' AS Tablo, COUNT(*) AS KayitSayisi FROM Oda
UNION ALL SELECT N'Misafir', COUNT(*) FROM Misafir
UNION ALL SELECT N'Rezervasyon', COUNT(*) FROM Rezervasyon
UNION ALL SELECT N'Konaklama', COUNT(*) FROM Konaklama;
GO

EXEC sp_BosOdalariGetir
    @GirisTarihi = '20260105',
    @CikisTarihi = '20260108',
    @OdaTipiID = NULL;
GO

EXEC sp_KonaklamaToplamTutar @KonaklamaID = 1;
GO

EXEC sp_AylikDolulukVeGelirRaporu @Yil = 2026, @Ay = 1;
GO

SELECT * FROM vw_BugununGirisCikisListesi;
SELECT * FROM vw_OdaGuncelDurum ORDER BY OdaNumarasi;
GO


SET STATISTICS IO ON;
SET STATISTICS TIME ON;
SELECT *
FROM Rezervasyon
WHERE OdaID = 1
  AND GirisTarihi < '20260201'
  AND CikisTarihi > '20260115';
SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;
GO