SET "THE_FULL_PATH=%~f0"
SET "FILE_NAME=%~nx0"

CALL C:\HCC\Code\Batches\Batch_Logger.bat %THE_FULL_PATH% START

REM **************************************************************
REM START - Generate %TODAY%
REM **************************************************************
set "YYYY=%DATE:~10,4%"
set "MM=%DATE:~4,2%"
set "DD=%DATE:~7,2%"
set "TODAY=%YYYY%%MM%%DD%"
REM **************************************************************
REM END - Generate %TODAY%
REM **************************************************************

SET Log=C:\HCC\Logs\202_Load_GMI_Files_%TODAY%.log

echo TODAY: %TODAY% >> %Log%

echo Log: %Log% >> %Log%

echo CD \HCC\Files >> %Log%
CD \HCC\Files >> %Log%

REM **************************************************************
REM START - Load "Yest" Tables
REM **************************************************************
echo sqlcmd -Q"EXEC [dbo].[PROC_Load_Yest_Tables]" -d gmidata -S ncusprdsql01.database.windows.net -U dorsqladmin -P bjTT6hw$ig9Bkq -b -h-1 >> %Log%
sqlcmd -Q"EXEC [dbo].[PROC_Load_Yest_Tables]" -d gmidata -S ncusprdsql01.database.windows.net -U dorsqladmin -P bjTT6hw$ig9Bkq -b -h-1 >> %Log%
IF %errorlevel% NEQ 0 GOTO GENERROR
REM **************************************************************
REM END - Load "Yest" Tables
REM **************************************************************

REM **************************************************************
REM START - Generate %YESTERDAY%
REM **************************************************************
FOR /F "usebackq tokens=*" %%t IN (`powershell -NoProfile -Command "(Get-Date).AddDays(-1).ToString('yyyyMMdd')"`) DO (SET "YESTERDAY=%%t")
REM FOR /F "usebackq tokens=*" %%t IN (`powershell -NoProfile -Command "(Get-Date).AddDays(-2).ToString('yyyyMMdd')"`) DO (SET "YESTERDAY=%%t")

echo Yesterday: >> %Log%
echo %YESTERDAY% >> %Log%
REM **************************************************************
REM END - Generate %YESTERDAY%
REM **************************************************************

REM **************************************************************
REM START - Generate Current_Processing_Date.txt
REM **************************************************************
echo DEL Current_Processing_Date.txt >> %Log%
DEL Current_Processing_Date.txt >> %Log%

echo creating Current_Processing_Date.txt ... >> %Log%
echo %YESTERDAY% > Current_Processing_Date.txt

echo DIR Current_Processing_Date.txt >> %Log%
DIR Current_Processing_Date.txt >> %Log%
REM **************************************************************
REM END - Generate Current_Processing_Date.txt
REM **************************************************************

REM **************************************************************
REM START - Load [dbo].[Current_Processing_Date]
REM **************************************************************
echo sqlcmd -Q"TRUNCATE TABLE [dbo].[Current_Processing_Date]" -d gmidata -S ncusprdsql01.database.windows.net -b -U dorsqladmin -P bjTT6hw$ig9Bkq >> %Log%
sqlcmd -Q"TRUNCATE TABLE [dbo].[Current_Processing_Date]" -d gmidata -S ncusprdsql01.database.windows.net -b -U dorsqladmin -P bjTT6hw$ig9Bkq >> %Log%
IF %errorlevel% NEQ 0 GOTO GENERROR

echo bcp [dbo].[Current_Processing_Date] in C:\HCC\Files\Current_Processing_Date.txt -f C:\HCC\Code\Format_Files\Current_Processing_Date.FMT -m50 -d gmidata -S ncusprdsql01.database.windows.net -U dorsqladmin -P bjTT6hw$ig9Bkq -h"TABLOCK" >> %Log%
bcp [dbo].[Current_Processing_Date] in C:\HCC\Files\Current_Processing_Date.txt -f C:\HCC\Code\Format_Files\Current_Processing_Date.FMT -m50 -d gmidata -S ncusprdsql01.database.windows.net -U dorsqladmin -P bjTT6hw$ig9Bkq -h"TABLOCK" >> %Log%
IF %errorlevel% NEQ 0 GOTO GENERROR
REM **************************************************************
REM END - Load [dbo].[Current_Processing_Date]
REM **************************************************************

REM **************************************************************
REM START - Load [dbo].[Current_Information]
REM **************************************************************
echo sqlcmd -Q"EXEC [dbo].[PROC_Update_Current_Information_with_Current_Processing_Date]" -d gmidata -S ncusprdsql01.database.windows.net -U dorsqladmin -P bjTT6hw$ig9Bkq -b -h-1 >> %Log%
sqlcmd -Q"EXEC [dbo].[PROC_Update_Current_Information_with_Current_Processing_Date]" -d gmidata -S ncusprdsql01.database.windows.net -U dorsqladmin -P bjTT6hw$ig9Bkq -b -h-1 >> %Log%
IF %errorlevel% NEQ 0 GOTO GENERROR
REM **************************************************************
REM END - Load [dbo].[Current_Information]
REM **************************************************************

REM **************************************************************
REM START - Generate File Variables
REM **************************************************************
SET DOREMAILA3_ZIP_File="\\dormansftp1.file.core.windows.net\sftp\GMI\Dorman Reports\DOREMAILA3%YESTERDAY%.zip"
SET GMIMNYF1_ZIP_File="\\dormansftp1.file.core.windows.net\sftp\GMI\Dorman Reports\GMIMNYF1%YESTERDAY%.zip"
SET GMIPOSF1_ZIP_File="\\dormansftp1.file.core.windows.net\sftp\GMI\Dorman Reports\GMIPOSF1%YESTERDAY%.zip"
SET GMIST4F1_ZIP_File="\\dormansftp1.file.core.windows.net\sftp\GMI\Dorman Reports\GMIST4F1%YESTERDAY%.zip"
SET GNACMFF1_ZIP_File="\\dormansftp1.file.core.windows.net\sftp\GMI\Dorman Reports\GNACMFF1%YESTERDAY%.zip"
SET GNACMFF4_ZIP_File="\\dormansftp1.file.core.windows.net\sftp\GMI\Dorman Reports\GNACMFF4%YESTERDAY%.zip"

echo DOREMAILA3_ZIP_File: %DOREMAILA3_ZIP_File% >> %Log%
echo GMIMNYF1_ZIP_File: %GMIMNYF1_ZIP_File% >> %Log%
echo GMIPOSF1_ZIP_File: %GMIPOSF1_ZIP_File% >> %Log%
echo GMIST4F1_ZIP_File: %GMIST4F1_ZIP_File% >> %Log%
echo GNACMFF1_ZIP_File: %GNACMFF1_ZIP_File% >> %Log%
echo GNACMFF4_ZIP_File: %GNACMFF4_ZIP_File% >> %Log%
REM **************************************************************
REM END - Generate File Variables
REM **************************************************************

REM **************************************************************
REM START - Check For Files
REM **************************************************************
:CHECK_FOR_FILES
IF NOT EXIST %DOREMAILA3_ZIP_File% (
	echo %time% - %DOREMAILA3_ZIP_File% is not available... >> %Log%
	GOTO SNOOZE
)

IF NOT EXIST %GMIMNYF1_ZIP_File% (
	echo %time% - %GMIMNYF1_ZIP_File% is not available... >> %Log%
	GOTO SNOOZE
)

IF NOT EXIST %GMIPOSF1_ZIP_File% (
	echo %time% - %GMIPOSF1_ZIP_File% is not available... >> %Log%
	GOTO SNOOZE
)

IF NOT EXIST %GMIST4F1_ZIP_File% (
	echo %time% - %GMIST4F1_ZIP_File% is not available... >> %Log%
	GOTO SNOOZE
)

IF NOT EXIST %GNACMFF1_ZIP_File% (
	echo %time% - %GNACMFF1_ZIP_File% is not available... >> %Log%
	GOTO SNOOZE
)

IF NOT EXIST %GNACMFF4_ZIP_File% (
	echo %time% - %GNACMFF4_ZIP_File% is not available... >> %Log%
	GOTO SNOOZE
)

GOTO GETFILES

:SNOOZE
set /A _TEMPCOUNT=%_TEMPCOUNT% +1
IF %_TEMPCOUNT% LEQ 360 (
	echo %time% - Attempt %_TEMPCOUNT%, will wait a minute... >> %Log%
	TIMEOUT /T 60
	GOTO CHECK_FOR_FILES
) ELSE (
	echo %time% - Attempt %_TEMPCOUNT%, not waiting anymore. >> %Log%
	GOTO GENERROR
)

GOTO CHECK_FOR_FILES
REM **************************************************************
REM END - Check For Files
REM **************************************************************

:GETFILES
REM **************************************************************
REM START - "Sleep" before Processing Files
REM **************************************************************
echo %time% - Files are available, "timeout" for 3 minutes... >> %Log%
echo timeout /t 180 /nobreak >> %Log%
timeout /t 180 /nobreak >> %Log%
echo %time% - ...done with "timeout". >> %Log%
REM **************************************************************
REM END - "Sleep" before Processing Files
REM **************************************************************

REM **************************************************************
REM START - Get GMI Files
REM **************************************************************
echo DEL *.csv >> %Log%
DEL *.csv >> %Log%

echo DEL *.zip >> %Log%
DEL *.zip >> %Log%

echo COPY "\\dormansftp1.file.core.windows.net\sftp\GMI\Dorman Reports\*%YESTERDAY%.zip" >> %Log%
COPY "\\dormansftp1.file.core.windows.net\sftp\GMI\Dorman Reports\*%YESTERDAY%.zip" >> %Log%

echo DIR *.zip >> %Log%
DIR *.zip >> %Log%

echo "C:\Program Files\7-Zip\7z" e *%YESTERDAY%.zip >> %Log%
"C:\Program Files\7-Zip\7z" e *%YESTERDAY%.zip >> %Log%

echo DIR *%YESTERDAY%*.csv >> %Log%
DIR *%YESTERDAY%*.csv >> %Log%
REM **************************************************************
REM END - Get GMI Files
REM **************************************************************

REM **************************************************************
REM START - Truncate Raw Tables
REM **************************************************************
echo sqlcmd -Q"TRUNCATE TABLE [dbo].[GMIMNYF1_File_Raw]" -d gmidata -S ncusprdsql01.database.windows.net -b -U dorsqladmin -P bjTT6hw$ig9Bkq >> %Log%
sqlcmd -Q"TRUNCATE TABLE [dbo].[GMIMNYF1_File_Raw]" -d gmidata -S ncusprdsql01.database.windows.net -b -U dorsqladmin -P bjTT6hw$ig9Bkq >> %Log%
IF %errorlevel% NEQ 0 GOTO GENERROR

echo sqlcmd -Q"TRUNCATE TABLE [dbo].[GMIPOSF1_File_Raw]" -d gmidata -S ncusprdsql01.database.windows.net -b -U dorsqladmin -P bjTT6hw$ig9Bkq >> %Log%
sqlcmd -Q"TRUNCATE TABLE [dbo].[GMIPOSF1_File_Raw]" -d gmidata -S ncusprdsql01.database.windows.net -b -U dorsqladmin -P bjTT6hw$ig9Bkq >> %Log%
IF %errorlevel% NEQ 0 GOTO GENERROR

echo sqlcmd -Q"TRUNCATE TABLE [dbo].[GMIST4F1_File_Raw]" -d gmidata -S ncusprdsql01.database.windows.net -b -U dorsqladmin -P bjTT6hw$ig9Bkq >> %Log%
sqlcmd -Q"TRUNCATE TABLE [dbo].[GMIST4F1_File_Raw]" -d gmidata -S ncusprdsql01.database.windows.net -b -U dorsqladmin -P bjTT6hw$ig9Bkq >> %Log%
IF %errorlevel% NEQ 0 GOTO GENERROR

echo sqlcmd -Q"TRUNCATE TABLE [dbo].[GNACMFF1_File_Raw]" -d gmidata -S ncusprdsql01.database.windows.net -b -U dorsqladmin -P bjTT6hw$ig9Bkq >> %Log%
sqlcmd -Q"TRUNCATE TABLE [dbo].[GNACMFF1_File_Raw]" -d gmidata -S ncusprdsql01.database.windows.net -b -U dorsqladmin -P bjTT6hw$ig9Bkq >> %Log%
IF %errorlevel% NEQ 0 GOTO GENERROR

echo sqlcmd -Q"TRUNCATE TABLE [dbo].[GNACMFF4_File_Raw]" -d gmidata -S ncusprdsql01.database.windows.net -b -U dorsqladmin -P bjTT6hw$ig9Bkq >> %Log%
sqlcmd -Q"TRUNCATE TABLE [dbo].[GNACMFF4_File_Raw]" -d gmidata -S ncusprdsql01.database.windows.net -b -U dorsqladmin -P bjTT6hw$ig9Bkq >> %Log%
IF %errorlevel% NEQ 0 GOTO GENERROR

echo sqlcmd -Q"TRUNCATE TABLE [dbo].[DOREMAILA3_File_Raw]" -d gmidata -S ncusprdsql01.database.windows.net -b -U dorsqladmin -P bjTT6hw$ig9Bkq >> %Log%
sqlcmd -Q"TRUNCATE TABLE [dbo].[DOREMAILA3_File_Raw]" -d gmidata -S ncusprdsql01.database.windows.net -b -U dorsqladmin -P bjTT6hw$ig9Bkq >> %Log%
IF %errorlevel% NEQ 0 GOTO GENERROR
REM **************************************************************
REM END - Truncate Raw Tables
REM **************************************************************

REM **************************************************************
REM START - Load Raw Tables
REM **************************************************************
echo bcp [dbo].[GMIMNYF1_File_Raw] in C:\HCC\Files\GMIMNYF1%YESTERDAY%.csv -f C:\HCC\Code\Format_Files\GMIMNYF1_File.xml -m50 -d gmidata -S ncusprdsql01.database.windows.net -U dorsqladmin -P bjTT6hw$ig9Bkq -h"TABLOCK" -F 2 >> %Log%
bcp [dbo].[GMIMNYF1_File_Raw] in C:\HCC\Files\GMIMNYF1%YESTERDAY%.csv -f C:\HCC\Code\Format_Files\GMIMNYF1_File.xml -m50 -d gmidata -S ncusprdsql01.database.windows.net -U dorsqladmin -P bjTT6hw$ig9Bkq -h"TABLOCK" -F 2 >> %Log%
IF %errorlevel% NEQ 0 GOTO GENERROR

echo bcp [dbo].[GMIPOSF1_File_Raw] in C:\HCC\Files\GMIPOSF1%YESTERDAY%.csv -f C:\HCC\Code\Format_Files\GMIPOSF1_File.xml -m50 -d gmidata -S ncusprdsql01.database.windows.net -U dorsqladmin -P bjTT6hw$ig9Bkq -h"TABLOCK" -F 2 >> %Log%
bcp [dbo].[GMIPOSF1_File_Raw] in C:\HCC\Files\GMIPOSF1%YESTERDAY%.csv -f C:\HCC\Code\Format_Files\GMIPOSF1_File.xml -m50 -d gmidata -S ncusprdsql01.database.windows.net -U dorsqladmin -P bjTT6hw$ig9Bkq -h"TABLOCK" -F 2 >> %Log%
IF %errorlevel% NEQ 0 GOTO GENERROR

echo bcp [dbo].[GMIST4F1_File_Raw] in C:\HCC\Files\GMIST4F1%YESTERDAY%.csv -f C:\HCC\Code\Format_Files\GMIST4F1_File.xml -m50 -d gmidata -S ncusprdsql01.database.windows.net -U dorsqladmin -P bjTT6hw$ig9Bkq -h"TABLOCK" -F 2 >> %Log%
bcp [dbo].[GMIST4F1_File_Raw] in C:\HCC\Files\GMIST4F1%YESTERDAY%.csv -f C:\HCC\Code\Format_Files\GMIST4F1_File.xml -m50 -d gmidata -S ncusprdsql01.database.windows.net -U dorsqladmin -P bjTT6hw$ig9Bkq -h"TABLOCK" -F 2 >> %Log%
IF %errorlevel% NEQ 0 GOTO GENERROR

echo bcp [dbo].[GNACMFF1_File_Raw] in C:\HCC\Files\GNACMFF1%YESTERDAY%.csv -f C:\HCC\Code\Format_Files\GNACMFF1_File.xml -m50 -d gmidata -S ncusprdsql01.database.windows.net -U dorsqladmin -P bjTT6hw$ig9Bkq -h"TABLOCK" -F 2 >> %Log%
bcp [dbo].[GNACMFF1_File_Raw] in C:\HCC\Files\GNACMFF1%YESTERDAY%.csv -f C:\HCC\Code\Format_Files\GNACMFF1_File.xml -m50 -d gmidata -S ncusprdsql01.database.windows.net -U dorsqladmin -P bjTT6hw$ig9Bkq -h"TABLOCK" -F 2 >> %Log%
IF %errorlevel% NEQ 0 GOTO GENERROR

echo bcp [dbo].[GNACMFF4_File_Raw] in C:\HCC\Files\GNACMFF4%YESTERDAY%.csv -f C:\HCC\Code\Format_Files\GNACMFF4_File.xml -m50 -d gmidata -S ncusprdsql01.database.windows.net -U dorsqladmin -P bjTT6hw$ig9Bkq -h"TABLOCK" -F 2 >> %Log%
bcp [dbo].[GNACMFF4_File_Raw] in C:\HCC\Files\GNACMFF4%YESTERDAY%.csv -f C:\HCC\Code\Format_Files\GNACMFF4_File.xml -m50 -d gmidata -S ncusprdsql01.database.windows.net -U dorsqladmin -P bjTT6hw$ig9Bkq -h"TABLOCK" -F 2 >> %Log%
IF %errorlevel% NEQ 0 GOTO GENERROR

echo bcp [dbo].[DOREMAILA3_File_Raw] in C:\HCC\Files\DOREMAILA3%YESTERDAY%.csv -f C:\HCC\Code\Format_Files\DOREMAILA3_File.xml -m50 -d gmidata -S ncusprdsql01.database.windows.net -U dorsqladmin -P bjTT6hw$ig9Bkq -h"TABLOCK" -F 2 >> %Log%
bcp [dbo].[DOREMAILA3_File_Raw] in C:\HCC\Files\DOREMAILA3%YESTERDAY%.csv -f C:\HCC\Code\Format_Files\DOREMAILA3_File.xml -m50 -d gmidata -S ncusprdsql01.database.windows.net -U dorsqladmin -P bjTT6hw$ig9Bkq -h"TABLOCK" -F 2 >> %Log%
IF %errorlevel% NEQ 0 GOTO GENERROR
REM **************************************************************
REM END - Load Raw Tables
REM **************************************************************

REM **************************************************************
REM START - Load Current Tables
REM **************************************************************
echo sqlcmd -Q"EXEC [dbo].[PROC_Load_GMIMNYF1_File_Current]" -d gmidata -S ncusprdsql01.database.windows.net -U dorsqladmin -P bjTT6hw$ig9Bkq -b -h-1 >> %Log%
sqlcmd -Q"EXEC [dbo].[PROC_Load_GMIMNYF1_File_Current]" -d gmidata -S ncusprdsql01.database.windows.net -U dorsqladmin -P bjTT6hw$ig9Bkq -b -h-1 >> %Log%
IF %errorlevel% NEQ 0 GOTO GENERROR

echo sqlcmd -Q"EXEC [dbo].[PROC_Load_GMIPOSF1_File_Current]" -d gmidata -S ncusprdsql01.database.windows.net -U dorsqladmin -P bjTT6hw$ig9Bkq -b -h-1 >> %Log%
sqlcmd -Q"EXEC [dbo].[PROC_Load_GMIPOSF1_File_Current]" -d gmidata -S ncusprdsql01.database.windows.net -U dorsqladmin -P bjTT6hw$ig9Bkq -b -h-1 >> %Log%
IF %errorlevel% NEQ 0 GOTO GENERROR

echo sqlcmd -Q"EXEC [dbo].[PROC_Load_GMIST4F1_File_Current]" -d gmidata -S ncusprdsql01.database.windows.net -U dorsqladmin -P bjTT6hw$ig9Bkq -b -h-1 >> %Log%
sqlcmd -Q"EXEC [dbo].[PROC_Load_GMIST4F1_File_Current]" -d gmidata -S ncusprdsql01.database.windows.net -U dorsqladmin -P bjTT6hw$ig9Bkq -b -h-1 >> %Log%
IF %errorlevel% NEQ 0 GOTO GENERROR

echo sqlcmd -Q"EXEC [dbo].[PROC_Load_GNACMFF1_File_Current]" -d gmidata -S ncusprdsql01.database.windows.net -U dorsqladmin -P bjTT6hw$ig9Bkq -b -h-1 >> %Log%
sqlcmd -Q"EXEC [dbo].[PROC_Load_GNACMFF1_File_Current]" -d gmidata -S ncusprdsql01.database.windows.net -U dorsqladmin -P bjTT6hw$ig9Bkq -b -h-1 >> %Log%
IF %errorlevel% NEQ 0 GOTO GENERROR

echo sqlcmd -Q"EXEC [dbo].[PROC_Load_GNACMFF4_File_Current]" -d gmidata -S ncusprdsql01.database.windows.net -U dorsqladmin -P bjTT6hw$ig9Bkq -b -h-1 >> %Log%
sqlcmd -Q"EXEC [dbo].[PROC_Load_GNACMFF4_File_Current]" -d gmidata -S ncusprdsql01.database.windows.net -U dorsqladmin -P bjTT6hw$ig9Bkq -b -h-1 >> %Log%
IF %errorlevel% NEQ 0 GOTO GENERROR

echo sqlcmd -Q"EXEC [dbo].[PROC_Load_DOREMAILA3_File_Current]" -d gmidata -S ncusprdsql01.database.windows.net -U dorsqladmin -P bjTT6hw$ig9Bkq -b -h-1 >> %Log%
sqlcmd -Q"EXEC [dbo].[PROC_Load_DOREMAILA3_File_Current]" -d gmidata -S ncusprdsql01.database.windows.net -U dorsqladmin -P bjTT6hw$ig9Bkq -b -h-1 >> %Log%
IF %errorlevel% NEQ 0 GOTO GENERROR
REM **************************************************************
REM END - Load Current Tables
REM **************************************************************

REM **************************************************************
REM START - Load [dbo].[Registered_Representatives_Current]
REM **************************************************************
echo sqlcmd -Q"EXEC [dbo].[PROC_Load_Registered_Representatives_Current]" -d gmidata -S ncusprdsql01.database.windows.net -U dorsqladmin -P bjTT6hw$ig9Bkq -b -h-1 >> %Log%
sqlcmd -Q"EXEC [dbo].[PROC_Load_Registered_Representatives_Current]" -d gmidata -S ncusprdsql01.database.windows.net -U dorsqladmin -P bjTT6hw$ig9Bkq -b -h-1 >> %Log%
IF %errorlevel% NEQ 0 GOTO GENERROR
REM **************************************************************
REM END - Load [dbo].[Registered_Representatives_Current]
REM **************************************************************

REM **************************************************************
REM START - Load "SOD" Tables
REM **************************************************************
echo sqlcmd -Q"EXEC [dbo].[PROC_Load_GMI_Customer_Master]" -d gmidata -S ncusprdsql01.database.windows.net -U dorsqladmin -P bjTT6hw$ig9Bkq -b -h-1 >> %Log%
sqlcmd -Q"EXEC [dbo].[PROC_Load_GMI_Customer_Master]" -d gmidata -S ncusprdsql01.database.windows.net -U dorsqladmin -P bjTT6hw$ig9Bkq -b -h-1 >> %Log%
IF %errorlevel% NEQ 0 GOTO GENERROR

echo sqlcmd -Q"EXEC [dbo].[PROC_Load_GMI_SOD_Money]" -d gmidata -S ncusprdsql01.database.windows.net -U dorsqladmin -P bjTT6hw$ig9Bkq -b -h-1 >> %Log%
sqlcmd -Q"EXEC [dbo].[PROC_Load_GMI_SOD_Money]" -d gmidata -S ncusprdsql01.database.windows.net -U dorsqladmin -P bjTT6hw$ig9Bkq -b -h-1 >> %Log%
IF %errorlevel% NEQ 0 GOTO GENERROR

echo sqlcmd -Q"EXEC [dbo].[PROC_Load_GMI_SOD_Positions_Detailed]" -d gmidata -S ncusprdsql01.database.windows.net -U dorsqladmin -P bjTT6hw$ig9Bkq -b -h-1 >> %Log%
sqlcmd -Q"EXEC [dbo].[PROC_Load_GMI_SOD_Positions_Detailed]" -d gmidata -S ncusprdsql01.database.windows.net -U dorsqladmin -P bjTT6hw$ig9Bkq -b -h-1 >> %Log%
IF %errorlevel% NEQ 0 GOTO GENERROR

echo sqlcmd -Q"EXEC [dbo].[PROC_Load_GMI_Contracts_SOD]" -d gmidata -S ncusprdsql01.database.windows.net -U dorsqladmin -P bjTT6hw$ig9Bkq -b -h-1 >> %Log%
sqlcmd -Q"EXEC [dbo].[PROC_Load_GMI_Contracts_SOD]" -d gmidata -S ncusprdsql01.database.windows.net -U dorsqladmin -P bjTT6hw$ig9Bkq -b -h-1 >> %Log%
IF %errorlevel% NEQ 0 GOTO GENERROR

echo sqlcmd -Q"EXEC [dbo].[PROC_Load_GMI_Contracts_History]" -d gmidata -S ncusprdsql01.database.windows.net -U dorsqladmin -P bjTT6hw$ig9Bkq -b -h-1 >> %Log%
sqlcmd -Q"EXEC [dbo].[PROC_Load_GMI_Contracts_History]" -d gmidata -S ncusprdsql01.database.windows.net -U dorsqladmin -P bjTT6hw$ig9Bkq -b -h-1 >> %Log%
IF %errorlevel% NEQ 0 GOTO GENERROR

echo sqlcmd -Q"EXEC [dbo].[PROC_Load_GMI_Products]" -d gmidata -S ncusprdsql01.database.windows.net -U dorsqladmin -P bjTT6hw$ig9Bkq -b -h-1 >> %Log%
sqlcmd -Q"EXEC [dbo].[PROC_Load_GMI_Products]" -d gmidata -S ncusprdsql01.database.windows.net -U dorsqladmin -P bjTT6hw$ig9Bkq -b -h-1 >> %Log%
IF %errorlevel% NEQ 0 GOTO GENERROR

echo sqlcmd -Q"EXEC [dbo].[PROC_Load_GMI_Snapshot_SOD]" -d gmidata -S ncusprdsql01.database.windows.net -U dorsqladmin -P bjTT6hw$ig9Bkq -b -h-1 >> %Log%
sqlcmd -Q"EXEC [dbo].[PROC_Load_GMI_Snapshot_SOD]" -d gmidata -S ncusprdsql01.database.windows.net -U dorsqladmin -P bjTT6hw$ig9Bkq -b -h-1 >> %Log%
IF %errorlevel% NEQ 0 GOTO GENERROR

echo sqlcmd -Q"EXEC [dbo].[PROC_Load_Groups]" -d gmidata -S ncusprdsql01.database.windows.net -U dorsqladmin -P bjTT6hw$ig9Bkq -b -h-1 >> %Log%
sqlcmd -Q"EXEC [dbo].[PROC_Load_Groups]" -d gmidata -S ncusprdsql01.database.windows.net -U dorsqladmin -P bjTT6hw$ig9Bkq -b -h-1 >> %Log%
IF %errorlevel% NEQ 0 GOTO GENERROR

echo sqlcmd -Q"EXEC [dbo].[PROC_Load_Group_Members]" -d gmidata -S ncusprdsql01.database.windows.net -U dorsqladmin -P bjTT6hw$ig9Bkq -b -h-1 >> %Log%
sqlcmd -Q"EXEC [dbo].[PROC_Load_Group_Members]" -d gmidata -S ncusprdsql01.database.windows.net -U dorsqladmin -P bjTT6hw$ig9Bkq -b -h-1 >> %Log%
IF %errorlevel% NEQ 0 GOTO GENERROR
REM **************************************************************
REM END - Load "SOD" Tables
REM **************************************************************

REM **************************************************************
REM START - Load History Tables
REM **************************************************************
echo sqlcmd -Q"EXEC [dbo].[PROC_Load_MNYF1_File_History_with_GMIMNYF1_File_Current]" -d gmidata -S ncusprdsql01.database.windows.net -U dorsqladmin -P bjTT6hw$ig9Bkq -b -h-1 >> %Log%
sqlcmd -Q"EXEC [dbo].[PROC_Load_MNYF1_File_History_with_GMIMNYF1_File_Current]" -d gmidata -S ncusprdsql01.database.windows.net -U dorsqladmin -P bjTT6hw$ig9Bkq -b -h-1 >> %Log%
IF %errorlevel% NEQ 0 GOTO GENERROR

echo sqlcmd -Q"EXEC [dbo].[PROC_Load_ST4F1_File_History_with_GMIST4F1_File_Current]" -d gmidata -S ncusprdsql01.database.windows.net -U dorsqladmin -P bjTT6hw$ig9Bkq -b -h-1 >> %Log%
sqlcmd -Q"EXEC [dbo].[PROC_Load_ST4F1_File_History_with_GMIST4F1_File_Current]" -d gmidata -S ncusprdsql01.database.windows.net -U dorsqladmin -P bjTT6hw$ig9Bkq -b -h-1 >> %Log%
IF %errorlevel% NEQ 0 GOTO GENERROR

echo sqlcmd -Q"EXEC [dbo].[PROC_Load_Commission_Fees_Volume_History_with_GMIST4F1_File_Current]" -d gmidata -S ncusprdsql01.database.windows.net -U dorsqladmin -P bjTT6hw$ig9Bkq -b -h-1 >> %Log%
sqlcmd -Q"EXEC [dbo].[PROC_Load_Commission_Fees_Volume_History_with_GMIST4F1_File_Current]" -d gmidata -S ncusprdsql01.database.windows.net -U dorsqladmin -P bjTT6hw$ig9Bkq -b -h-1 >> %Log%
IF %errorlevel% NEQ 0 GOTO GENERROR

echo sqlcmd -Q"EXEC [dbo].[PROC_Load_Commission_Fees_Volume_History_2]" -d gmidata -S ncusprdsql01.database.windows.net -U dorsqladmin -P bjTT6hw$ig9Bkq -b -h-1 >> %Log%
sqlcmd -Q"EXEC [dbo].[PROC_Load_Commission_Fees_Volume_History_2]" -d gmidata -S ncusprdsql01.database.windows.net -U dorsqladmin -P bjTT6hw$ig9Bkq -b -h-1 >> %Log%
IF %errorlevel% NEQ 0 GOTO GENERROR
REM **************************************************************
REM END - Load History Tables
REM **************************************************************

REM **************************************************************
REM START - Run 205_Dump_GMI_Files_Current.bat
REM **************************************************************
CALL C:\HCC\Code\Batches\205_Dump_GMI_Files_Current
REM **************************************************************
REM END - Run 205_Dump_GMI_Files_Current.bat
REM **************************************************************

REM reset these variables after calling 205_Dump_GMI_Files_Current.bat
SET "THE_FULL_PATH=%~f0"
SET "FILE_NAME=%~nx0"

GOTO DONE

:GENERROR
SET emailSubject="ERROR - %FILE_NAME%"
SET emailBody="There was an ERROR with %THE_FULL_PATH%"
C:\HCC\Code\VBScript\send_email.vbs %emailSubject% %emailBody%
CALL C:\HCC\Code\Batches\Batch_Logger.bat %THE_FULL_PATH% ERROR
EXIT

:DONE
SET emailSubject="Success - %FILE_NAME%"
SET emailBody="%THE_FULL_PATH% ran successfully"
C:\HCC\Code\VBScript\send_email.vbs %emailSubject% %emailBody%
CALL C:\HCC\Code\Batches\Batch_Logger.bat %THE_FULL_PATH% END
EXIT