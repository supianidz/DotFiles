-- Prefer high-quality native Bluetooth A2DP codecs (LDAC / aptX HD / aptX / AAC / SBC)
-- SBC-XQ disabled because F-410E chipset drops packets / crackles on dual-channel SBC-XQ
bluez_monitor.properties["bluez5.enable-sbc-xq"] = false
bluez_monitor.properties["bluez5.enable-msbc"] = true
bluez_monitor.properties["bluez5.enable-hw-volume"] = true
bluez_monitor.properties["bluez5.codecs"] = "[ ldac aptx_hd aptx aac sbc ]"
