@echo off
setlocal enabledelayedexpansion

REM ===== Deploy Central =====
set "REPO_URL=https://github.com/Aksl-Ushindi/Central.git"
set "REPO_DIR=%USERPROFILE%\Desktop\GitHub\Central"
set "SOURCE_DIR=C:\Users\Darboux\Desktop\API\1.Central"
set "BR=main"

where git >nul 2>&1 || (echo [ERREUR] Git non trouvé & pause & exit /b 1)

REM --- Clonage si nécessaire ---
if not exist "%REPO_DIR%\.git" (
  if not exist "%REPO_DIR%" mkdir "%REPO_DIR%"
  git clone "%REPO_URL%" "%REPO_DIR%" || (echo [ERREUR] Clone KO & pause & exit /b 1)
)

REM --- MAJ depuis GitHub ---
pushd "%REPO_DIR%"
git checkout "%BR%" 2>nul
git pull origin "%BR%"
popd

REM --- Copie des fichiers du dossier source ---
robocopy "%SOURCE_DIR%" "%REPO_DIR%" /E /R:1 /W:1 ^
 /XD .git node_modules .next dist build ^
 /XF Thumbs.db desktop.ini .DS_Store >nul

REM --- Crée/Met à jour index.html depuis Central.html ---
if exist "%REPO_DIR%\Central.html" (
  copy /Y "%REPO_DIR%\Central.html" "%REPO_DIR%\index.html" >nul
)

REM --- Commit & push ---
pushd "%REPO_DIR%"
git add -A
git diff --cached --quiet && (echo [INFO] Rien à pousser & popd & goto :end)
git commit -m "Deploy Central (%date% %time%)"
git push origin "%BR%"
popd

:end
echo.
echo [TIP] Si GitHub Pages est activé (main/root), l'URL sera :
echo       https://aksl-ushindi.github.io/Central/
echo.
pause
