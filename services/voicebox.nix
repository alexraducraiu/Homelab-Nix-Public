{ config, pkgs, lib, ... }:

{
  networking.hostName = "voicebox";

  # ----------------------------
  # Wyoming Whisper (STT)
  # ----------------------------
  services.wyoming.faster-whisper.servers."stt" = {
    enable = true;
    uri = "tcp://0.0.0.0:10300";

    model = "base";
    device = "cpu";
    beamSize = 1;

    language = "en";

    extraArgs = [ ];
  };

  # ----------------------------
  # Wyoming Piper (TTS)
  # ----------------------------
  services.wyoming.piper.servers."tts" = {
    enable = true;
    uri = "tcp://0.0.0.0:10200";

    voice = "en_US-lessac-medium";
    useCUDA = false;
    streaming = true;

    extraArgs = [ ];
  };

  # ----------------------------
  # Firewall
  # ----------------------------
  networking.firewall.allowedTCPPorts = [
    10300 # STT
    10200 # TTS
  ];
}
