@echo off
setlocal EnableExtensions EnableDelayedExpansion

rem run from script folder
pushd "%~dp0"

rem load .env (ignore blank lines and comment lines)
if exist ".\.env" (
  for /f "usebackq tokens=* delims=" %%L in (".\.env") do (
    set "line=%%L"
    if not "!line!"=="" if not "!line:~0,1!"=="#" if not "!line:~0,1!"==";" (
      for /f "tokens=1* delims==" %%K in ("!line!") do (
        if not "%%K"=="" (
          set "%%~K=%%~L"
        )
      )
    )
  )
) else (
  echo Warning: env not found
)

rem show loaded non-secret info for debugging (do not print secrets)
if defined AWS_ACCESS_KEY_ID echo AWS_ACCESS_KEY_ID=%AWS_ACCESS_KEY_ID%
if defined AWS_SECRET_ACCESS_KEY echo AWS_SECRET_ACCESS_KEY=%AWS_ACCESS_KEY_ID%
if defined AWS_DEFAULT_REGION echo AWS_DEFAULT_REGION=%AWS_DEFAULT_REGION%

rem show which credentials/config will be used
echo.
echo ===== Credential Introspection =====
if defined AWS_PROFILE echo - AWS_PROFILE=%AWS_PROFILE%
if defined AWS_ACCESS_KEY_ID echo - AWS_ACCESS_KEY_ID=%AWS_ACCESS_KEY_ID%
if defined AWS_REGION echo - AWS_REGION=%AWS_REGION%
if defined AWS_DEFAULT_REGION echo - AWS_DEFAULT_REGION=%AWS_DEFAULT_REGION%

where aws >nul 2>&1
if not errorlevel 1 (
  echo.
  echo AWS CLI config resolution:
  aws configure list

  echo.
  echo "Is this credential working? (Showing UserId means yes)"
  aws sts get-caller-identity
) else (
  echo AWS CLI not found on PATH; skipping credential introspection.
)
echo ===== End Credential Introspection =====
echo.

rem run terraform with passed args
terraform %*

popd
exit /b %errorlevel%
