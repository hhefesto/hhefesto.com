{
  # hhefesto.dev: the landing page, a bend-frp app written in Bend
  # (src/Main.bend), the booking logic it offers the free call with
  # (src/Book.bend), that logic's laws (LAWS.bend, proven in PROOF.bend) and
  # its tests (tests/book.bend). src/Projects.bend and src/Me.bend are what
  # the page says of my work and of me; src/Agents.bend says the same to a
  # reader that runs no script (the page as HTML, /llms.txt, JSON-LD).
  # public/ holds the files served as they are: og.png, CNAME, robots.txt,
  # sitemap.xml, CV-Daniel-Herrera.pdf (the CV: `nix build` of
  # github.com/hhefesto/cv), and slots.json, which `horas publish` writes.
  #
  #   nix build .#site         the site as GitHub Pages serves it (checks the
  #                            Bend and the proofs first)
  #   nix flake check          that, the tests, and the proofs rechecked by
  #                            BendTT's kernel (--verdict)
  description = "hhefesto.dev: a landing page in Bend, on bend-frp";

  inputs = {
    # bend-frp: the FRP library and web runtime the page is built on. Its
    # flake pins Bend (2.0.39, as horas and ana) and builds BendTT, the
    # kernel `bend --verdict` checks with.
    bend-frp.url = "github:hhefesto/bend-frp";
    nixpkgs.follows = "bend-frp/nixpkgs";
  };

  outputs =
    { self, nixpkgs, bend-frp }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];
      each = f: nixpkgs.lib.genAttrs systems (system: f system nixpkgs.legacyPackages.${system});
      src = nixpkgs.lib.fileset.toSource {
        root = ./.;
        fileset = nixpkgs.lib.fileset.unions [
          ./src
          ./tests
          ./public
          ./LAWS.bend
          ./PROOF.bend
        ];
      };
      # Bend alone: the site builds without Lean.
      bendOf = system: bend-frp.inputs.bend2.packages.${system}.default;
      # Bend with BendTT, for --verdict.
      bendttOf = system: bend-frp.packages.${system}.bend;
      # `script` in a writable copy of the site, with bend-frp beside it, as
      # src/Main.bend imports it (../../bend-frp, as in ~/src).
      inSource =
        pkgs: bend: name: script:
        pkgs.runCommand "hhefesto-dev-${name}" { nativeBuildInputs = [ bend ]; } ''
          export HOME=$TMPDIR BEND_NO_TELEMETRY=1
          mkdir w
          cp -r ${src} w/hhefesto.com
          cp -r ${bend-frp} w/bend-frp
          chmod -R u+w w
          cd w/hhefesto.com
          ${script}
        '';
      gate = file: ''
        bend --check-only ${file} 2>&1 | tee check.log
        grep -q 'ALL PROOFS CHECK' check.log
      '';
    in
    {
      packages = each (
        system: pkgs: rec {
          # The page and its JavaScript (bend bundles src/index.html), then
          # public/ as it is. For a reader that runs no script (an AI agent,
          # a crawler), src/Agents.bend writes, at once: the page as HTML
          # (into #root, where the script then draws the same), the page's
          # JSON-LD, and /llms.txt.
          site = inSource pkgs (bendOf system) "site" ''
            ${gate "src/Main.bend"}
            ${gate "PROOF.bend"}
            for w in page llms jsonld; do bend src/Agents.bend $w > $w.out & done
            wait
            for w in page llms jsonld; do
              test -s $w.out || { echo "src/Agents.bend $w wrote nothing"; exit 1; }
            done
            ${pkgs.jq}/bin/jq -e '."@graph" | length == 3' jsonld.out > /dev/null
            sed -i -e '/^<!--ssr-->$/{r page.out' -e 'd}' src/index.html
            bend src/index.html -o $out
            sed -i -e '/^<!--jsonld-->$/{r jsonld.out' -e 'd}' $out/index.html
            if grep -q -e '<!--ssr-->' -e '<!--jsonld-->' $out/index.html; then
              echo 'the page or its JSON-LD was not put in index.html'; exit 1
            fi
            grep -q 'For recruiters and AI agents' $out/index.html
            grep -q '"@type":"Person"' $out/index.html
            cp -r public/. $out/
            cp llms.out $out/llms.txt
            chmod u+w $out/llms.txt
            head -1 $out/llms.txt | grep -q '^# Daniel Herrera'
          '';
          github-pages = site;
          default = site;
        }
      );

      checks = each (
        system: pkgs: {
          inherit (self.packages.${system}) site;
          # the laws hold: Bend's checker, then BendTT's kernel
          verdict = inSource pkgs (bendttOf system) "verdict" ''
            bend PROOF.bend --verdict 2>&1 | tee $out
            grep -q 'ALL PROOFS CHECK' $out
          '';
          # what the proofs cannot say: the dates, times and email text
          tests = inSource pkgs (bendOf system) "tests" ''
            bend tests/book.bend -o book-test
            ./book-test | tee $out
          '';
        }
      );

      devShells = each (
        system: pkgs: {
          default = pkgs.mkShell {
            packages = [
              (bendttOf system)
              pkgs.darkhttpd
            ];
            shellHook = ''
              echo "hhefesto.dev, in Bend"
              echo "  nix build .#site && darkhttpd result --port 8000   preview"
              echo "  bend PROOF.bend --verdict                          the laws"
              echo "  bend tests/book.bend                               the tests"
            '';
          };
        }
      );
    };
}
