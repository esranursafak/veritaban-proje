BEGIN TRY
    BEGIN TRANSACTION;
        UPDATE dbo.SezonFiyati
        SET GecelikFiyat = GecelikFiyat + 100
        WHERE SezonFiyatiID = 1;

        SELECT N'SezonFiyati_TestIcinde' AS Asama, *
        FROM dbo.SezonFiyati
        WHERE SezonFiyatiID = 1;
    ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
GO

SELECT N'SezonFiyati_RollbackSonrasi' AS Asama, *
FROM dbo.SezonFiyati
WHERE SezonFiyatiID = 1;
GO