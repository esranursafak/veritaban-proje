CREATE TABLE Kullanici (
    KullaniciID INT PRIMARY KEY IDENTITY(1,1),
    KullaniciAdi NVARCHAR(50) NOT NULL,
    Eposta NVARCHAR(100) NOT NULL,
    SifreHash NVARCHAR(255) NOT NULL,
    Rol NVARCHAR(20) NOT NULL,
    KayitTarihi DATETIME2 DEFAULT GETDATE(),
    AktifMi BIT DEFAULT 1
);
GO

CREATE TABLE OdaTipi (
    OdaTipiID INT PRIMARY KEY IDENTITY(1,1),
    TipAdi NVARCHAR(50) NOT NULL,
    Aciklama NVARCHAR(255) NULL,
    Kapasite INT NOT NULL
);
GO

CREATE TABLE EkHizmet (
    EkHizmetID INT PRIMARY KEY IDENTITY(1,1),
    HizmetAdi NVARCHAR(100) NOT NULL,
    Aciklama NVARCHAR(255) NULL,
    BirimFiyat DECIMAL(10,2) NOT NULL,
    AktifMi BIT DEFAULT 1
);
GO

CREATE TABLE SezonFiyati (
    SezonFiyatiID INT PRIMARY KEY IDENTITY(1,1),
    OdaTipiID INT NOT NULL,
    SezonAdi NVARCHAR(50) NOT NULL,
    BaslangicTarihi DATE NOT NULL,
    BitisTarihi DATE NOT NULL,
    GecelikFiyat DECIMAL(10,2) NOT NULL,
    CONSTRAINT FK_SezonFiyati_OdaTipi FOREIGN KEY (OdaTipiID) REFERENCES OdaTipi(OdaTipiID)
);
GO

CREATE TABLE Misafir (
    MisafirID INT PRIMARY KEY IDENTITY(1,1),
    Ad NVARCHAR(50) NOT NULL,
    Soyad NVARCHAR(50) NOT NULL,
    TCNo CHAR(11) NOT NULL,
    Telefon NVARCHAR(20) NOT NULL,
    Eposta NVARCHAR(100) NULL,
    KullaniciID INT NULL,
    CONSTRAINT FK_Misafir_Kullanici FOREIGN KEY (KullaniciID) REFERENCES Kullanici(KullaniciID)
);
GO

CREATE TABLE Personel (
    PersonelID INT PRIMARY KEY IDENTITY(1,1),
    Ad NVARCHAR(50) NOT NULL,
    Soyad NVARCHAR(50) NOT NULL,
    Telefon NVARCHAR(20) NOT NULL,
    Gorev NVARCHAR(50) NOT NULL,
    IseBaslamaTarihi DATE NOT NULL,
    KullaniciID INT NULL,
    CONSTRAINT FK_Personel_Kullanici FOREIGN KEY (KullaniciID) REFERENCES Kullanici(KullaniciID)
);
GO

CREATE TABLE IslemLog (
    LogID INT PRIMARY KEY IDENTITY(1,1),
    KullaniciID INT NULL,
    TabloAdi NVARCHAR(50) NOT NULL,
    IslemTuru NVARCHAR(20) NOT NULL,
    EskiDeger NVARCHAR(MAX) NULL,
    YeniDeger NVARCHAR(MAX) NULL,
    IslemTarihi DATETIME2 DEFAULT GETDATE(),
    CONSTRAINT FK_IslemLog_Kullanici FOREIGN KEY (KullaniciID) REFERENCES Kullanici(KullaniciID)
);
GO

CREATE TABLE Oda (
    OdaID INT PRIMARY KEY IDENTITY(1,1),
    OdaTipiID INT NOT NULL,
    OdaNumarasi NVARCHAR(10) NOT NULL,
    Durum NVARCHAR(20) NOT NULL DEFAULT N'Bos',
    CONSTRAINT FK_Oda_OdaTipi FOREIGN KEY (OdaTipiID) REFERENCES OdaTipi(OdaTipiID)
);
GO

CREATE TABLE Rezervasyon (
    RezervasyonID INT PRIMARY KEY IDENTITY(1,1),
    MisafirID INT NOT NULL,
    OdaID INT NOT NULL,
    GirisTarihi DATE NOT NULL,
    CikisTarihi DATE NOT NULL,
    RezervasyonTarihi DATETIME2 DEFAULT GETDATE(),
    Durum NVARCHAR(20) NOT NULL,
    CONSTRAINT FK_Rezervasyon_Misafir FOREIGN KEY (MisafirID) REFERENCES Misafir(MisafirID),
    CONSTRAINT FK_Rezervasyon_Oda FOREIGN KEY (OdaID) REFERENCES Oda(OdaID)
);
GO

CREATE TABLE TemizlikKaydi (
    TemizlikID INT PRIMARY KEY IDENTITY(1,1),
    OdaID INT NOT NULL,
    PersonelID INT NOT NULL,
    TemizlikTarihi DATETIME2 NOT NULL,
    Durum NVARCHAR(20) NOT NULL,
    Aciklama NVARCHAR(255) NULL,
    CONSTRAINT FK_TemizlikKaydi_Oda FOREIGN KEY (OdaID) REFERENCES Oda(OdaID),
    CONSTRAINT FK_TemizlikKaydi_Personel FOREIGN KEY (PersonelID) REFERENCES Personel(PersonelID)
);
GO

CREATE TABLE Konaklama (
    KonaklamaID INT PRIMARY KEY IDENTITY(1,1),
    RezervasyonID INT NOT NULL UNIQUE,
    GercekGirisTarihi DATETIME2 NOT NULL,
    GercekCikisTarihi DATETIME2 NULL,
    CheckInPersonelID INT NULL,
    CheckOutPersonelID INT NULL,
    Durum NVARCHAR(20) NOT NULL,
    CONSTRAINT FK_Konaklama_Rezervasyon FOREIGN KEY (RezervasyonID) REFERENCES Rezervasyon(RezervasyonID),
    CONSTRAINT FK_Konaklama_CheckInPersonel FOREIGN KEY (CheckInPersonelID) REFERENCES Personel(PersonelID),
    CONSTRAINT FK_Konaklama_CheckOutPersonel FOREIGN KEY (CheckOutPersonelID) REFERENCES Personel(PersonelID)
);
GO

CREATE TABLE Odeme (
    OdemeID INT PRIMARY KEY IDENTITY(1,1),
    KonaklamaID INT NOT NULL,
    PersonelID INT NULL,
    Tutar DECIMAL(10,2) NOT NULL,
    OdemeTarihi DATETIME2 DEFAULT GETDATE(),
    OdemeYontemi NVARCHAR(30) NOT NULL,
    Durum NVARCHAR(20) NOT NULL,
    CONSTRAINT FK_Odeme_Konaklama FOREIGN KEY (KonaklamaID) REFERENCES Konaklama(KonaklamaID),
    CONSTRAINT FK_Odeme_Personel FOREIGN KEY (PersonelID) REFERENCES Personel(PersonelID)
);
GO

CREATE TABLE KonaklamaHizmeti (
    KonaklamaHizmetiID INT PRIMARY KEY IDENTITY(1,1),
    KonaklamaID INT NOT NULL,
    EkHizmetID INT NOT NULL,
    Adet INT NOT NULL,
    BirimFiyat DECIMAL(10,2) NOT NULL,
    HizmetTarihi DATETIME2 DEFAULT GETDATE(),
    CONSTRAINT FK_KonaklamaHizmeti_Konaklama FOREIGN KEY (KonaklamaID) REFERENCES Konaklama(KonaklamaID),
    CONSTRAINT FK_KonaklamaHizmeti_EkHizmet FOREIGN KEY (EkHizmetID) REFERENCES EkHizmet(EkHizmetID)
);
GO
