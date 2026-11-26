# Framework Laptop 13 (AMD Ryzen AI 300 Series / HX 370).
# Generated with `nixos-generate-config --no-filesystems`; filesystems, LUKS
# and swap come from ./disk.nix via disko.
{ config, lib, pkgs, modulesPath, inputs, ... }:

{
  imports =
    [ (modulesPath + "/installer/scan/not-detected.nix")
      inputs.nixos-hardware.nixosModules.framework-amd-ai-300-series
      ./disk.nix
    ];

  boot.initrd.availableKernelModules = [ "nvme" "xhci_pci" "thunderbolt" "usb_storage" "sd_mod" ];
  boot.initrd.kernelModules = [ "dm-snapshot" ];
  boot.kernelModules = [ "kvm-amd" ];
  boot.extraModulePackages = [ ];

  # nixos-hardware already disables PSR; Panel Replay (its successor) still
  # flickers on partial updates like moving windows.
  hardware.amdgpu.dcDebugMask.disableReplay = true;

  # Speaker EQ profile; the stock tuning is thin and tinny.
  # Its default target is the ACP "HiFi__Speaker__sink", but nixos-hardware
  # also blacklists ACP, so the speakers surface as generic HDA analog-stereo.
  hardware.framework.laptop13.audioEnhancement = {
    enable = true;
    rawDeviceName = "alsa_output.pci-0000_c1_00.6.analog-stereo";
  };
  # The filter sink hardcodes priority.session 1009, which ties the raw analog
  # sink's own 1009 (1000 for dev 0, +9 for analog-*). WirePlumber breaks the
  # tie in the raw node's favour, makes the *hidden* node the default sink, and
  # every stream then fails to link to it ("2 of 2 PipeWire links failed to
  # activate"). Demote the raw node so the filter is the default; Bluetooth
  # (1010) and USB (1100+) still outrank both.
  services.pipewire.wireplumber.extraConfig."51-framework-speakers-default" = {
    "monitor.alsa.rules" = [{
      matches = [{
        "node.name" = config.hardware.framework.laptop13.audioEnhancement.rawDeviceName;
      }];
      actions.update-props."priority.session" = 1000;
    }];
  };
  # Community EC module: fan, LEDs and battery controls under sysfs.
  hardware.framework.enableKmod = true;

  fileSystems."/persist".neededForBoot = true;

  impermanence-wipe = {
    enable = true;
    device = "/dev/mapper/pool-root";
    subvolume = "@/root";
    retentionDays = 30;
  };

  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
  hardware.cpu.amd.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;
  hardware.enableRedistributableFirmware = true;

  # Radeon 890M: VA-API comes from mesa's radeonsi, enabled by hardware.graphics.
  hardware.graphics.enable = true;

  hardware.printers = {
    ensurePrinters = [
      {
        name = "holdens_printer";
        description = "HP LaserJet CP1025NW";
        location = "Home";
        deviceUri = "dnssd://HP%20LaserJet%20CP1025nw._pdl-datastream._tcp.local/";
        model = "HP/hp-laserjet_cp1025nw.ppd.gz";
      }
    ];
  };
}
