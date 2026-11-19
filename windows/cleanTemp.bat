@rem @title        Clean Temp
@rem @version      0.1.0
@rem @author       La Gia Huy
@rem @since        2025-08-06
@rem @updated      2025-08-06
@rem @engine       Windows batch (cmd.exe)
@rem @target       Windows
@rem @about        Deletes the %TEMP% folder and empties the Recycle Bin, without asking.
@rem
rd %temp% /s /q

md %temp%

powershell -Command "Clear-RecycleBin -Force"
