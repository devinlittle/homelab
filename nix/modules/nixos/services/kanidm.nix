{ pkgs, config }: {

  sops.secrets = {
    cloudflare_dns_api_token = { };
    "kanidm/admin_password" = {
      owner = "kanidm";
    };
    "kanidm/idm_admin_password" = {
      owner = "kanidm";
    };
  };

  sops.templates."cloudflare-acme.env".content = ''
    CLOUDFLARE_DNS_API_TOKEN=${config.sops.placeholder.cloudflare_dns_api_token}
  '';

  security.acme = {
    acceptTerms = true;
    defaults = {
      email = "me@devinlittle.net";
      dnsProvider = "cloudflare";
      environmentFile = config.sops.templates."cloudflare-acme.env".path;
      dnsResolver = "1.1.1.1:53";
    };

    certs."home.devinlittle.net" = {
      domain = "*.home.devinlittle.net";
      extraDomainNames = [ "home.devinlittle.net" ];
      group = "kanidm";
      reloadServices = [ "kanidm.service" ];
    };
  };

  services.kanidm = {
    enable = true;
    package = pkgs.kanidmWithSecretProvisioning_1_12;

    server = {
      enable = true;
      settings = {
        origin = "https://devinlittle.net";
        domain = "auth.home.devinlittle.net";
        bindaddress = "0.0.0.0:8443";
        tls_chain = "${config.security.acme.certs."home.devinlittle.net".directory}/fullchain.pem";
        tls_key = "${config.security.acme.certs."home.devinlittle.net".directory}/key.pem";
        online_backup = {
          path = "/var/backup/kanidm";
          schedule = "00 03 * * *";
          versions = 7;
        };
      };
    };

    provision = {
      enable = true;
      adminPasswordFile = config.sops.secrets."kanidm/admin_password".path;
      idmAdminPasswordFile = config.sops.secrets."kanidm/idm_admin_password".path;

      persons.devin = {
        displayName = "Devin";
        mailAddresses = [ "devin@devinlittle.net" ];
        groups = [
          "devin"
          "homelab_admins"
        ];

        enableUnix = true;
        uidNumber = 1000;
      };

      groups = {
        devin = {
          enableUnix = true;
          gidNumber = 1000;
        };
        homelab_admins = {
          enableUnix = true;
          gidNumber = 2000;
        };
      };

    };
  };

  users.users.kanidm.extraGroups = [ "acme" ];
}
