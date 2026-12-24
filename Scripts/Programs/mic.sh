#!/data/data/com.termux/files/usr/bin/bash
# Installs a 'mic' command that bridges the MicServer app's PCM stream
# into PulseAudio as a microphone source.
#
# The MicServer APK (holds RECORD_AUDIO, streams the mic on TCP 4040)
# must be installed separately and started before running 'mic'.
set -e

BIN="$PREFIX/bin/mic"

cat > "$BIN" <<'SH'
#!/data/data/com.termux/files/usr/bin/bash
# bridge the MicServer app's PCM stream into PulseAudio as a mic source.
pulseaudio --start

FIFO="$PREFIX/tmp/mic.fifo"

# clear any old module and stale pipe, then make a fresh source.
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
echo "installed. open the MicServer app, tap Start, then run: mic"
