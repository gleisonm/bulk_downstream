@echo off
cd /d "C:\Users\User\Downloads\bulk_downstream"
set "PATH=C:\Program Files\R\R-4.5.3\bin\x64;%PATH%"
"C:\Users\User\AppData\Local\Programs\Positron\resources\app\quarto\bin\quarto.exe" render asthma_analysis.qmd --to html
