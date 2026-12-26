{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:
{
  services.printing = {
    enable = true;
    drivers = [ pkgs.brlaser ];
  };

  hardware.printers = {
    ensureDefaultPrinter = "Brother_Laser";
    ensurePrinters = [
      {
        name = "Brother_Laser";
        deviceUri = "ipp://192.168.1.173/ipp";
        location = "home";
        model = "everywhere";
      }
    ];
  };

}
