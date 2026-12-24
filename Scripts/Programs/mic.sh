#!/data/data/com.termux/files/usr/bin/bash
# Installs the MicServer app + a 'mic' command that bridges its PCM
# stream into PulseAudio as a microphone source.
set -e

RAW="https://raw.githubusercontent.com/Warlord19winter/Termux-Desktop-Srcripts/main/Scripts/Programs"

# install the 'mic' bridge command.
BIN="$PREFIX/bin/mic"
cat > "$BIN" <<'SH'
#!/data/data/com.termux/files/usr/bin/bash
# bridge the MicServer app's PCM stream into PulseAudio as a mic source.
pulseaudio --start

FIFO="$PREFIX/tmp/mic.fifo"
pactl unload-module module-pipe-source
rm -f "$FIFO"
pactl load-module module-pipe-source source_name=mic file="$FIFO" \
    format=s16le rate=48000 channels=1
pactl set-default-source mic

echo "mic source ready - pulling audio from the app (Ctrl-C to stop)"
while true; do
    cat < /dev/tcp/127.0.0.1/4040 > "$FIFO"
    sleep 1
done
SH
chmod +x "$BIN"

# download the MicServer app and open the installer.
echo "downloading the MicServer app..."
curl -fsSL "$RAW/micserver.apk" -o "$HOME/micserver.apk"
echo "opening the installer - tap Install..."
termux-open "$HOME/micserver.apk"

echo "done. open MicServer, tap Start, then run: mic"
