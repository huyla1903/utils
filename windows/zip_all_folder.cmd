@rem @title        Zip All Folders
@rem @version      0.1.0
@rem @author       La Gia Huy
@rem @since        2021-06-07
@rem @updated      2021-06-07
@rem @engine       Windows batch (cmd.exe)
@rem @target       Windows; 7-Zip
@rem @about        Zips every subfolder of the current folder into its own .zip with 7-Zip.
@rem
 for /d %%X in (*) do "%ProgramFiles%\7-Zip\7z.exe" a "%%X.zip" "%%X\"
