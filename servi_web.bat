@echo off
rem Serve la versione web del prototipo, per provarla in un browser. Si ferma con Ctrl+C.
rem Sul PC: http://localhost:8000 .
rem Godot nel web vuole un contesto sicuro: HTTPS, oppure l'indirizzo localhost. Per questo
rem dal telefono l'indirizzo del PC sulla rete di casa (http://192.168.x.x:8000) non basta.
rem Sul telefono Android si passa dal cavo USB, con il debug USB acceso, lanciando sul PC
rem   adb reverse tcp:8000 tcp:8000
rem (adb sta in AppData\Local\Android\Sdk\platform-tools), e sul telefono si apre http://localhost:8000 .
rem Il server parla HTTP/1.1, che tiene aperta la connessione: con HTTP/1.0 adb taglia la coda
rem dei file grandi quando il server chiude.
rem La versione web e esportata senza thread: non servono intestazioni speciali (COOP/COEP).
cd /d "%~dp0esportazioni\web"
python -m http.server 8000 --protocol HTTP/1.1
