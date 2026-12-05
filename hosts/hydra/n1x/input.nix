{
  environment.etc."libinput/local-overrides.quirks".text = ''
    [ASUS ProArt P14 N1x keyboard]
    MatchUdevType=keyboard
    MatchBus=i2c
    MatchVendor=0x0B05
    MatchProduct=0x4B42
    AttrKeyboardIntegration=internal
  '';
}
