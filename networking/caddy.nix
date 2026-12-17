{ pkgs, ... }:
{
  imports = [ ./networkSetup.nix ];

  services.caddy = {
    enable = true;
    environmentFile = "/var/lib/caddy/cloudflare.env";
    package = pkgs.caddy.withPlugins {
      plugins = [
        "github.com/caddy-dns/cloudflare@v0.2.4"
      ];
      hash = "sha256-rpvV/CHi6aqTqJbMtoSDuOUIENkhOdXwbOiXtOkJEmw=";
    };
    extraConfig = ''
      *.deprived.dev {
        tls {
          dns cloudflare {env.CF_API_TOKEN}
        }
        reverse_proxy * 192.168.50.59:30332
      }
    '';
  };

  services.caddy.virtualHosts."immich.deprived.dev" = {
    extraConfig = ''
      reverse_proxy * 127.0.0.1:2283
    '';
  };

  services.caddy.virtualHosts."ha.deprived.dev" = {
    extraConfig = ''
      reverse_proxy 192.168.50.49:8123
    '';
  };

  services.caddy.virtualHosts."trans.deprived.dev" = {
    extraConfig = ''
      reverse_proxy 127.0.0.1:1422
    '';
  };

  # services.caddy.virtualHosts."argocd.deprived.dev" = {
  #   extraConfig = ''
  #     reverse_proxy https://127.0.0.1:4325 {
  #       header_up Host {host}
  #       transport http {
  #         tls_insecure_skip_verify
  #       }
  #     }
  #   '';
  # };
  # services.caddy.virtualHosts."argocd.deprived.dev" = {
  #   extraConfig = ''
  #     reverse_proxy * 10.0.0.2:4325
  #   '';
  # };

  services.caddy.virtualHosts."webui.deprived.dev" = {
    extraConfig = ''
      reverse_proxy * 192.168.50.59:30321
    '';
  };

  services.caddy.virtualHosts."slack-control.deprived.dev" = {
    extraConfig = ''
      reverse_proxy * 192.168.50.59:8099
    '';
  };

  # services.caddy.virtualHosts."yaaumma.com" = {
  #   extraConfig = ''
  #     redir https://www.yaaumma.com{uri} permanent
  #   '';
  # };

  # services.caddy.virtualHosts."api-ikhlas.systemfutura.com" = {
  #   extraConfig = ''
  #     reverse_proxy http://api.ikhlas.dk
  #   '';
  # };

  services.caddy.virtualHosts."jelly.deprived.dev" = {
    extraConfig = ''
      reverse_proxy * 192.168.50.59:8096
    '';
  };

  # Self-hosted NetBird (high-kube cluster NodePorts: server 30310, dashboard 30311)
  services.caddy.virtualHosts."netbird.deprived.dev" = {
    extraConfig = ''
      @grpc header Content-Type application/grpc*
      reverse_proxy @grpc h2c://192.168.50.82:30310 {
        flush_interval -1
      }

      @backend path /relay* /ws-proxy/* /api/* /oauth2/*
      reverse_proxy @backend 192.168.50.82:30310

      reverse_proxy /* 192.168.50.82:30311
    '';
  };

  services.caddy.virtualHosts."seer.deprived.dev" = {
    extraConfig = ''
      reverse_proxy * 192.168.50.59:5055
    '';
  };

  services.caddy.virtualHosts."theoriarr.deprived.internal" = {
    extraConfig = ''
      tls internal
      reverse_proxy * 192.168.50.59:6868
    '';
  };
  # services.caddy.virtualHosts."sonarr.deprived.internal" = {
  #   extraConfig = ''
  #     tls internal
  #     reverse_proxy * 192.168.50.59:8989
  #   '';
  # };
  #
  # services.caddy.virtualHosts."radarr.deprived.internal" = {
  #   extraConfig = ''
  #     tls internal
  #     reverse_proxy * 192.168.50.59:7878
  #   '';
  # };

  services.caddy.virtualHosts."prowlarr.deprived.internal" = {
    extraConfig = ''
      tls internal
      reverse_proxy * 192.168.50.59:9696
    '';
  };

  services.caddy.virtualHosts."qbit.deprived.internal" = {
    extraConfig = ''
      tls internal
      reverse_proxy * 192.168.50.59:8080
    '';
  };

  services.caddy.virtualHosts."metal.deprived.dev" = {
    extraConfig = ''
      reverse_proxy * 192.168.50.59:8000
    '';
  };
  services.caddy.virtualHosts."metal2.deprived.dev" = {
    extraConfig = ''
      reverse_proxy * 192.168.50.59:8001
    '';
  };
  services.caddy.virtualHosts."fitness.deprived.dev" = {
    extraConfig = ''
      reverse_proxy * 192.168.50.59:3004
    '';
  };

  services.caddy.virtualHosts."learncc4.deprived.dev" = {
    extraConfig = ''
      root * /var/www/learncc4
      file_server
      try_files {path} /index.html
    '';
  };
  # services.caddy.virtualHosts."penpot.deprived.dev" = {
  #   extraConfig = ''
  #     reverse_proxy * 127.0.0.1:5544
  #   '';
  # };
  services.caddy.virtualHosts."oc2.deprived.dev" = {
    extraConfig = ''
      reverse_proxy * 192.168.50.59:5233
    '';
  };
  services.caddy.virtualHosts."akupunktur-herlev.dk" = {
    extraConfig = ''
      redir https://www.akupunktur-herlev.dk{uri} 301
    '';
  };
  services.caddy.virtualHosts."www.akupunktur-herlev.dk" = {
    extraConfig = ''
      reverse_proxy 192.168.50.59:30320 {
         header_up Host {host}
         header_up X-Real-IP {remote_host}
         header_up X-Forwarded-Proto {scheme}
      }
    '';
  };

  # services.caddy.virtualHosts."devcam.deprived.dev" = {
  #   extraConfig = ''
  #     @protected not method OPTIONS
  #     basicauth @protected {
  #       alex $2a$14$GbqQnETcOz5fNEbS06Y0E.HxRIIgPKAK7OMijT1Bv63h3V6S/gwRG
  #     }
  #
  #     reverse_proxy * 192.168.50.58:3232
  #   '';
  # };

  services.caddy.virtualHosts."countr.devcam.deprived.dev" = {
    extraConfig = ''
      @protected not method OPTIONS
      basicauth @protected {
        countr $2a$14$FHE/HpcgwjwiUb5YilPX6.ligSHswruRiJGwDkG9GNWjpF78En7DC
      }

      reverse_proxy * 198.222.0.2:3232
    '';
  };
  services.caddy.virtualHosts."countr.deprived.dev" = {
    extraConfig = ''
      reverse_proxy * 127.0.0.1:5323
    '';
  };
  services.caddy.virtualHosts."countr.webhook.deprived.dev" = {
    extraConfig = ''
      reverse_proxy * 127.0.0.1:5324
    '';
  };
  # Countr statistics collector (Countr-Electronics/backend-rs). Only /health
  # and the token-protected /rebuild are exposed; the container publishes on
  # loopback, so Caddy is the only public edge.
  services.caddy.virtualHosts."countr.api.deprived.dev" = {
    extraConfig = ''
      encode zstd gzip
      reverse_proxy 127.0.0.1:8080
    '';
  };
  services.caddy.virtualHosts."static.deprived.dev" = {
    extraConfig = ''
      reverse_proxy * 192.168.50.82:6233
    '';
  };
  services.caddy.virtualHosts."vault.deprived.dev" = {
    extraConfig = ''
      reverse_proxy * 192.168.50.59:44442
    '';
  };

  services.caddy.virtualHosts."deprived.dev" = {
    extraConfig = ''
      reverse_proxy * 127.0.0.1:8883
    '';
  };

  # Local mirror of voixceleste.cc, served by the cluster "hrt" namespace
  # (hrt-sites NodePort 30350 on kube-metal; nginx selects the site by Host).
  # Plain HTTP on purpose: the domain only resolves via the local DNS server,
  # so Caddy can't obtain a public certificate for it.
  services.caddy.virtualHosts."http://voixceleste.cc" = {
    extraConfig = ''
      reverse_proxy 192.168.50.59:30350
    '';
  };

  services.caddy.virtualHosts."http://www.voixceleste.cc" = {
    extraConfig = ''
      redir http://voixceleste.cc{uri} 301
    '';
  };

  # Local mirror of hrtcafe.net, served by the cluster "hrt" namespace
  # (hrt-sites NodePort 30350 on kube-metal; nginx selects the site by Host).
  # Plain HTTP on purpose: the domain only resolves via the local DNS server,
  # so Caddy can't obtain a public certificate for it.
  services.caddy.virtualHosts."http://hrtcafe.net" = {
    extraConfig = ''
      reverse_proxy 192.168.50.59:30350
    '';
  };

  # Public HRT mirrors + landing page, all behind Authentik forward-auth
  # (one Authentik proxy provider per host, attached to the embedded outpost).
  # Served by the cluster "hrt" namespace; nginx selects the site by Host.
  services.caddy.virtualHosts."hrt.deprived.dev" = {
    extraConfig = ''
      forward_auth 192.168.50.59:30302 {
        uri /outpost.goauthentik.io/auth/caddy
        copy_headers X-Authentik-Username X-Authentik-Groups X-Authentik-Email X-Authentik-Name X-Authentik-Uid
      }
      reverse_proxy * 192.168.50.59:30350
    '';
  };

  services.caddy.virtualHosts."hrt.cafe.deprived.dev" = {
    extraConfig = ''
      forward_auth 192.168.50.59:30302 {
        uri /outpost.goauthentik.io/auth/caddy
        copy_headers X-Authentik-Username X-Authentik-Groups X-Authentik-Email X-Authentik-Name X-Authentik-Uid
      }
      reverse_proxy * 192.168.50.59:30350
    '';
  };

  services.caddy.virtualHosts."hrt.voix.deprived.dev" = {
    extraConfig = ''
      forward_auth 192.168.50.59:30302 {
        uri /outpost.goauthentik.io/auth/caddy
        copy_headers X-Authentik-Username X-Authentik-Groups X-Authentik-Email X-Authentik-Name X-Authentik-Uid
      }
      reverse_proxy * 192.168.50.59:30350
    '';
  };

  services.caddy.virtualHosts."http://www.hrtcafe.net" = {
    extraConfig = ''
      redir http://hrtcafe.net{uri} 301
    '';
  };

  services.caddy.virtualHosts."www.deprived.dev" = {
    extraConfig = ''
      reverse_proxy * 127.0.0.1:8883
    '';
  };

  # Github MaintainerCD hook for the deprived website
  services.caddy.virtualHosts."webhook.deprived.dev" = {
    extraConfig = ''
      reverse_proxy * 127.0.0.1:5322
    '';
  };

  services.caddy.virtualHosts."providarr.deprived.dev" = {
    extraConfig = ''
      reverse_proxy * 127.0.0.1:4155
    '';
  };

  services.caddy.virtualHosts."api.deprived.dev" = {
    extraConfig = ''
      @allowedOrigin header_regexp Origin ^https?://(localhost(:\d+)?|([a-z0-9-]+\.)*deprived\.dev)$
      	@hasOrigin header Origin *
      	@preflight method OPTIONS

      	@badOrigin {
      		not {
      			header_regexp Origin ^https?://(localhost(:\d+)?|([a-z0-9-]+\.)*deprived\.dev)$
      		}
      		header Origin *
      	}

      	@preflightAllowed {
      		method OPTIONS
      		header_regexp Origin ^https?://(localhost(:\d+)?|([a-z0-9-]+\.)*deprived\.dev)$
      	}

      	# Allowed preflight
      	handle @preflightAllowed {
      		header {
      			Access-Control-Allow-Methods "GET, POST, PUT, PATCH, DELETE"
      			Access-Control-Allow-Headers "{http.request.header.Access-Control-Request-Headers}"
      			Access-Control-Max-Age "3600"
      			Access-Control-Allow-Credentials "true"
      			Access-Control-Allow-Origin "{http.request.header.Origin}"
      			Vary "Origin"
      		}
      		respond "" 204
      	}

      	# Preflight but missing/bad origin
      	handle @preflight {
      		respond "CORS origin not allowed" 403
      	}

      	# Block actual requests with bad origin
      	handle @badOrigin {
      		respond "CORS origin not allowed" 403
      	}

      	# Allowed origins → proxy + always add CORS (even if upstream returns 204)
      	handle @allowedOrigin {
      		reverse_proxy 127.0.0.1:6333 {
      			header_down -Access-Control-*
      			header_down -Vary
      		}
      		header {
      			Access-Control-Allow-Origin "{http.request.header.Origin}"
      			Access-Control-Allow-Credentials "true"
      			Access-Control-Expose-Headers "Authorization"
      			Vary "Origin"
      		}
      	}

      	# No Origin: just proxy
      	handle {
      		reverse_proxy 127.0.0.1:6333
      	}
    '';
  };

  services.caddy.virtualHosts."pocket.deprived.dev" = {
    extraConfig = ''
      @allowedOrigin header_regexp Origin ^https?://(localhost(:\d+)?|([a-z0-9-]+\.)*deprived\.dev|([a-z0-9-]+\.)*countrbox\.com)$
      @hasOrigin header Origin *
      @preflight method OPTIONS

      @badOrigin {
          not {
              header_regexp Origin ^https?://(localhost(:\d+)?|([a-z0-9-]+\.)*deprived\.dev|([a-z0-9-]+\.)*countrbox\.com)$
          }
          header Origin *
      }

      @preflightAllowed {
          method OPTIONS
          header_regexp Origin ^https?://(localhost(:\d+)?|([a-z0-9-]+\.)*deprived\.dev|([a-z0-9-]+\.)*countrbox\.com)$
      }

      # Allowed preflight
      handle @preflightAllowed {
          header {
              Access-Control-Allow-Methods "GET, POST, PUT, PATCH, DELETE"
              Access-Control-Allow-Headers "{http.request.header.Access-Control-Request-Headers}"
              Access-Control-Max-Age "3600"
              Access-Control-Allow-Credentials "true"
              Access-Control-Allow-Origin "{http.request.header.Origin}"
              Vary "Origin"
          }
          respond "" 204
      }

      # Preflight but missing/bad origin
      handle @preflight {
          respond "CORS origin not allowed" 403
      }

      # Block actual requests with bad origin
      handle @badOrigin {
          respond "CORS origin not allowed" 403
      }

      # Allowed origins → proxy + always add CORS (even if upstream returns 204)
      handle @allowedOrigin {
          reverse_proxy 127.0.0.1:3433 {
              header_down -Access-Control-*
              header_down -Vary
          }
          header {
              Access-Control-Allow-Origin "{http.request.header.Origin}"
              Access-Control-Allow-Credentials "true"
              Access-Control-Expose-Headers "Authorization"
              Vary "Origin"
          }
      }

      # No Origin: just proxy
      handle {
          reverse_proxy 127.0.0.1:3433
      }

    '';
  };

  services.caddy.virtualHosts."spotify.playing.deprived.dev" = {
    extraConfig = ''
      encode zstd gzip

      @preflight method OPTIONS
      handle @preflight {
        header {
          Access-Control-Allow-Origin "{http.request.header.Origin}"
          Access-Control-Allow-Methods "GET, POST, PUT, PATCH, DELETE, OPTIONS"
          Access-Control-Allow-Headers "{http.request.header.Access-Control-Request-Headers}"
          Access-Control-Allow-Credentials "true"
          Access-Control-Max-Age "600"
          Vary "Origin"
        }
        respond 204
      }

      @protected not method OPTIONS
      basicauth @protected {
        alex $2a$14$GbqQnETcOz5fNEbS06Y0E.HxRIIgPKAK7OMijT1Bv63h3V6S/gwRG
      }

      reverse_proxy 127.0.0.1:8800

      header {
        Access-Control-Allow-Origin "{http.request.header.Origin}"
        Access-Control-Allow-Methods "GET, POST, PUT, PATCH, DELETE, OPTIONS"
        Access-Control-Allow-Headers "{http.request.header.Access-Control-Request-Headers}"
        Access-Control-Allow-Credentials "true"
        Vary "Origin"
      }
    '';
  };

  services.caddy.virtualHosts."spotify.api.deprived.dev" = {
    extraConfig = ''
      encode zstd gzip

      # 1. CORS Headers
      # We switched "*" to "{header.Origin}" and added "Credentials: true"
      # This allows the browser to send the Authorization header safely.
      header {
          Access-Control-Allow-Origin "{header.Origin}"
          Access-Control-Allow-Methods "GET, POST, PUT, PATCH, DELETE, OPTIONS"
          Access-Control-Allow-Headers "Origin, X-Requested-With, Content-Type, Accept, Authorization"
          Access-Control-Allow-Credentials "true"
          Vary "Origin"
      }

      # 2. Handle Preflight (OPTIONS)
      # Must be defined before Basic Auth
      @options {
          method OPTIONS
      }
      respond @options 204

      # 3. Protect everything EXCEPT Options
      # (Fix: Ensure this is on a new line)
      @protected {
          not method OPTIONS
      }

      basicauth @protected {
          alex $2a$14$GbqQnETcOz5fNEbS06Y0E.HxRIIgPKAK7OMijT1Bv63h3V6S/gwRG
      }

      # 4. Proxy
      reverse_proxy 127.0.0.1:4142 {
          header_down -Access-Control-Allow-Origin
      }
    '';
  };

  services.caddy.virtualHosts."lyrics.deprived.dev" = {
    extraConfig = ''
      header {
          Access-Control-Allow-Origin "*"
          Access-Control-Allow-Methods "GET, POST, PUT, PATCH, DELETE, OPTIONS"
          Access-Control-Allow-Headers "Origin, X-Requested-With, Content-Type, Accept, Authorization"
      }

      @options {
          method OPTIONS
      }
      respond @options 204

      reverse_proxy * 127.0.0.1:7444
    '';
  };

  # Github MaintainerCD hook
  services.caddy.virtualHosts."lyrics.hook.deprived.dev" = {
    extraConfig = ''
      reverse_proxy * 127.0.0.1:7576
    '';
  };

  services.caddy.virtualHosts."docker.deprived.dev" = {
    extraConfig = ''
      reverse_proxy * 127.0.0.1:5000
    '';
  };

  services.caddy.virtualHosts."docker.ui.deprived.dev" = {
    extraConfig = ''
      reverse_proxy * 127.0.0.1:6842

    '';
  };

  # services.caddy.virtualHosts."zhenss.deprived.dev" = {
  #   extraConfig = ''
  #     reverse_proxy * 127.0.0.1:8388
  #   '';
  # };

  # ZCollection: built and served in the cluster (hrt/zcol) behind an Anubis
  # bot-challenge sidecar (NodePort 30351), and behind Authentik forward-auth.
  services.caddy.virtualHosts."zcol.deprived.dev" = {
    extraConfig = ''
      forward_auth 192.168.50.59:30302 {
        uri /outpost.goauthentik.io/auth/caddy
        copy_headers X-Authentik-Username X-Authentik-Groups X-Authentik-Email X-Authentik-Name X-Authentik-Uid
      }
      reverse_proxy * 192.168.50.59:30351 {
        header_up X-Real-IP {remote_host}
      }
    '';
  };

  # services.caddy.virtualHosts."zcollection.deprived.dev" = {
  #   extraConfig = ''
  #     reverse_proxy * 127.0.0.1:7577
  #   '';
  # };
  # services.caddy.virtualHosts."zcollection.mcd.deprived.dev" = {
  #   extraConfig = ''
  #     reverse_proxy * 127.0.0.1:7578
  #   '';
  # };

  # services.caddy.virtualHosts."direct.stream.deprived.dev" = {
  #   extraConfig = ''
  #     @allowKey {
  #       query key=0c156f3d-dc1d-489f-866e-69e306249e92
  #     }
  #
  #     route {
  #       handle @allowKey {
  #         reverse_proxy http://127.0.0.1:3344
  #       }
  #
  #       respond "Forbidden" 403
  #     }
  #   '';
  # };

  # services.caddy.virtualHosts."development.deprived.dev" = {
  #   extraConfig = ''
  #     reverse_proxy * 127.0.0.1:5173
  #   '';
  # };

  services.caddy.virtualHosts."dev.hook.deprived.dev" = {
    extraConfig = ''
      reverse_proxy * 127.0.0.1:3322
    '';
  };

  services.caddy.virtualHosts."internal.deprived.dev" = {
    extraConfig = ''
      # Only allow GET + POST
      @not_allowed {
        not method GET POST
      }
      respond @not_allowed 405

      # Auth (same as before): require auth for non-POST (i.e., GET)
      @protected {
        not method POST
      }
      basicauth @protected {
        git $2a$14$VlDba5ipUmRYKPYmjPql8.pa8vO7cYsmUf26cXzTk.MbHoRA/ZKJy
      }

      # /backup → 127.0.0.1:3435
      @backup path /backup*
      reverse_proxy @backup 127.0.0.1:3435

      # everything else → 127.0.0.1:3322
      reverse_proxy * 127.0.0.1:3322

    '';
  };

  # EQ rho-bridge, production. Loopback only: the bridge holds the Rho credential
  # and both bearer tokens, so Caddy is its only public edge.
  services.caddy.virtualHosts."rho.deprived.dev" = {
    extraConfig = ''
      encode gzip
      reverse_proxy 127.0.0.1:18080
      log {
        output file /var/log/caddy/rho-bridge-prod.log {
          roll_size 10MiB
          roll_keep 5
        }
      }
    '';
  };

  # high-kube cluster services (Kubernetes NodePorts on kube-metal)
  services.caddy.virtualHosts."gitea.deprived.dev" = {
    extraConfig = ''
      reverse_proxy * 192.168.50.59:30300
    '';
  };

  services.caddy.virtualHosts."grafana.deprived.dev" = {
    extraConfig = ''
      reverse_proxy * 192.168.50.59:30301
    '';
  };

  # Authentik identity provider (high-kube cluster NodePort)
  services.caddy.virtualHosts."auth.deprived.dev" = {
    extraConfig = ''
      reverse_proxy * 192.168.50.59:30302
    '';
  };

  # high-kube cluster UIs protected by Authentik forward auth
  services.caddy.virtualHosts."longhorn.deprived.dev" = {
    extraConfig = ''
      forward_auth 192.168.50.59:30302 {
        uri /outpost.goauthentik.io/auth/caddy
        copy_headers X-Authentik-Username X-Authentik-Groups X-Authentik-Email X-Authentik-Name X-Authentik-Uid X-Authentik-Jwt X-Authentik-Meta-Jwks X-Authentik-Meta-Outpost X-Authentik-Meta-Provider
      }
      reverse_proxy * 192.168.50.59:30303
    '';
  };

  services.caddy.virtualHosts."hubble.deprived.dev" = {
    extraConfig = ''
      forward_auth 192.168.50.59:30302 {
        uri /outpost.goauthentik.io/auth/caddy
        copy_headers X-Authentik-Username X-Authentik-Groups X-Authentik-Email X-Authentik-Name X-Authentik-Uid X-Authentik-Jwt X-Authentik-Meta-Jwks X-Authentik-Meta-Outpost X-Authentik-Meta-Provider
      }
      reverse_proxy * 192.168.50.59:30304
    '';
  };

  services.caddy.virtualHosts."prometheus.deprived.dev" = {
    extraConfig = ''
      forward_auth 192.168.50.59:30302 {
        uri /outpost.goauthentik.io/auth/caddy
        copy_headers X-Authentik-Username X-Authentik-Groups X-Authentik-Email X-Authentik-Name X-Authentik-Uid X-Authentik-Jwt X-Authentik-Meta-Jwks X-Authentik-Meta-Outpost X-Authentik-Meta-Provider
      }
      reverse_proxy * 192.168.50.59:30305
    '';
  };

  services.caddy.virtualHosts."alertmanager.deprived.dev" = {
    extraConfig = ''
      forward_auth 192.168.50.59:30302 {
        uri /outpost.goauthentik.io/auth/caddy
        copy_headers X-Authentik-Username X-Authentik-Groups X-Authentik-Email X-Authentik-Name X-Authentik-Uid X-Authentik-Jwt X-Authentik-Meta-Jwks X-Authentik-Meta-Outpost X-Authentik-Meta-Provider
      }
      reverse_proxy * 192.168.50.59:30306
    '';
  };

  # STT web UI is protected by Authentik forward-auth. API and WebSocket paths
  # stay directly reachable for non-browser clients (Vocalinux, Open WebUI,
  # scripts) and remain protected by the STT Bearer token.
  services.caddy.virtualHosts."stt.deprived.dev" = {
    extraConfig = ''
      @stt_api path /asr /asr/* /v1/audio/transcriptions /v1/realtime /v1/realtime/* /v1/listen /v1/listen/* /health /ping
      handle @stt_api {
        reverse_proxy * 192.168.50.59:30330 {
          flush_interval -1
        }
      }
      handle {
        forward_auth 192.168.50.59:30302 {
          uri /outpost.goauthentik.io/auth/caddy
          copy_headers X-Authentik-Username X-Authentik-Groups X-Authentik-Email X-Authentik-Name X-Authentik-Uid X-Authentik-Jwt X-Authentik-Meta-Jwks X-Authentik-Meta-Outpost X-Authentik-Meta-Provider
        }
        reverse_proxy * 192.168.50.59:30330 {
          flush_interval -1
        }
      }
    '';
  };

  # ---- Cluster admin tools (cluster-infra deploy/bare-metal/*) ----
  # Flux Web UI: does its own Authentik OIDC login.
  services.caddy.virtualHosts."flux.deprived.dev" = {
    extraConfig = ''
      reverse_proxy * 192.168.50.59:30360 {
        flush_interval -1
      }
    '';
  };

  # Headlamp: Authentik forward-auth, then SA token login.
  services.caddy.virtualHosts."headlamp.deprived.dev" = {
    extraConfig = ''
      forward_auth 192.168.50.59:30302 {
        uri /outpost.goauthentik.io/auth/caddy
        copy_headers X-Authentik-Username X-Authentik-Groups X-Authentik-Email X-Authentik-Name X-Authentik-Uid
      }
      reverse_proxy * 192.168.50.59:30363 {
        flush_interval -1
      }
    '';
  };

  services.caddy.virtualHosts."uptime.deprived.dev" = {
    extraConfig = ''
      forward_auth 192.168.50.59:30302 {
        uri /outpost.goauthentik.io/auth/caddy
        copy_headers X-Authentik-Username X-Authentik-Groups X-Authentik-Email X-Authentik-Name X-Authentik-Uid
      }
      reverse_proxy * 192.168.50.59:30362 {
        flush_interval -1
      }
    '';
  };

  services.caddy.virtualHosts."traefik-ui.deprived.dev" = {
    extraConfig = ''
      forward_auth 192.168.50.59:30302 {
        uri /outpost.goauthentik.io/auth/caddy
        copy_headers X-Authentik-Username X-Authentik-Groups X-Authentik-Email X-Authentik-Name X-Authentik-Uid
      }
      reverse_proxy * 192.168.50.59:30361 {
        flush_interval -1
      }
    '';
  };

  # Homarr: forward-auth gate + Homarr's own Authentik OIDC login.
  services.caddy.virtualHosts."home.deprived.dev" = {
    extraConfig = ''
      # API/MCP clients authenticate with a Homarr API key (validated by Homarr);
      # everything else goes through the Authentik forward-auth gate.
      @homarr_apikey header ApiKey *
      handle @homarr_apikey {
        reverse_proxy * 192.168.50.59:30364 {
          flush_interval -1
        }
      }
      handle {
        forward_auth 192.168.50.59:30302 {
          uri /outpost.goauthentik.io/auth/caddy
          copy_headers X-Authentik-Username X-Authentik-Groups X-Authentik-Email X-Authentik-Name X-Authentik-Uid
        }
        reverse_proxy * 192.168.50.59:30364 {
          flush_interval -1
        }
      }
    '';
  };

  # Harbor registry (cluster harbor namespace, NodePort 30510). No forward-auth:
  # Docker/containerd clients use Harbor's own auth (OIDC users, robot accounts).
  services.caddy.virtualHosts."harbor.deprived.dev" = {
    extraConfig = ''
      # Browser sign-in goes straight to Authentik OIDC (local admin: API only).
      redir /account/sign-in* /c/oidc/login 302
      request_body {
        max_size 0
      }
      reverse_proxy * 192.168.50.59:30510 {
        flush_interval -1
        transport http {
          read_timeout 30m
          write_timeout 30m
        }
      }
    '';
  };

  services.caddy.virtualHosts."instagram.deprived.dev" = {
    extraConfig = ''
      reverse_proxy * 192.168.50.59:30331
    '';
  };

  services.caddy.virtualHosts."www.instagram.deprived.dev" = {
    extraConfig = ''
      reverse_proxy * 192.168.50.59:30331
    '';
  };
}
