IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Rezervasyon_Oda_Tarih' AND object_id = OBJECT_ID(N'dbo.Rezervasyon'))
    CREATE INDEX IX_Rezervasyon_Oda_Tarih
    ON dbo.Rezervasyon (OdaID, GirisTarihi, CikisTarihi)
    INCLUDE (Durum, MisafirID);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Rezervasyon_Misafir' AND object_id = OBJECT_ID(N'dbo.Rezervasyon'))
    CREATE INDEX IX_Rezervasyon_Misafir
    ON dbo.Rezervasyon (MisafirID);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Odeme_Tarih_Durum' AND object_id = OBJECT_ID(N'dbo.Odeme'))
    CREATE INDEX IX_Odeme_Tarih_Durum
    ON dbo.Odeme (OdemeTarihi, Durum)
    INCLUDE (Tutar, KonaklamaID);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_SezonFiyati_OdaTipi_Tarih' AND object_id = OBJECT_ID(N'dbo.SezonFiyati'))
    CREATE INDEX IX_SezonFiyati_OdaTipi_Tarih
    ON dbo.SezonFiyati (OdaTipiID, BaslangicTarihi, BitisTarihi)
    INCLUDE (GecelikFiyat);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_TemizlikKaydi_Oda_Tarih' AND object_id = OBJECT_ID(N'dbo.TemizlikKaydi'))
    CREATE INDEX IX_TemizlikKaydi_Oda_Tarih
    ON dbo.TemizlikKaydi (OdaID, TemizlikTarihi DESC)
    INCLUDE (Durum);
GO