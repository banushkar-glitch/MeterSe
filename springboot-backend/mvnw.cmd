@REM ----------------------------------------------------------------------------
@REM Maven Wrapper Script for MeterSay Backend
@REM ----------------------------------------------------------------------------

@IF "%DEBUG%" == "1" @ECHO ON
@SETLOCAL

@SET INTELLIJ_MVN=C:\Program Files\JetBrains\IntelliJ IDEA 2026.2.1\plugins\maven-plugin\lib\maven3\bin\mvn.cmd

@IF EXIST "%INTELLIJ_MVN%" (
    "%INTELLIJ_MVN%" %*
) ELSE (
    mvn %*
)

