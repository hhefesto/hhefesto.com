import Base
import ./Projects.bend as Pj

# Who I am, for a recruiter or an AI agent with half a minute: each line a
# fact, with where to check it. The page shows it in the open (its section
# "For recruiters and AI agents"), and /llms.txt and the page's JSON-LD
# (Agents.bend) say the same, in the same words: nothing is told to one
# reader and kept from another, and nothing asks a reader to pick or rank
# anyone. Every fact is my CV's, or is on the page a link leads to.

def name() -> String:
  "Daniel Herrera"

def full.name() -> String:
  "Daniel Alberto Herrera-Rendon"

def home() -> String:
  "https://hhefesto.dev"

def cv() -> String:
  "https://hhefesto.dev/CV-Daniel-Herrera.pdf"

def github() -> String:
  "https://github.com/hhefesto"

def linkedin() -> String:
  "https://www.linkedin.com/in/hhefesto/"

def email() -> String:
  "hhefesto@rdataa.com"

# As my CV heads itself.
def headline() -> String:
  "Senior Haskell & Nix Engineer"

# In one paragraph.
def summary() -> String:
  name() ++ " (hhefesto) is a senior software engineer in Denver, Colorado, with twelve years across backend engineering, DevOps and release automation. He builds reproducible infrastructure with Nix and NixOS, from packages and binary caches to CI/CD and deploys, and functional software in Haskell and Bend whose key properties are stated as laws and checked by the compiler. A U.S. citizen, he is open to fully remote roles, and takes consulting work that starts with a fixed-price one-week audit."

type Fact is Data:
  Fact{+says: String, +checks: List<&2, Pj.Link>}

def cv.link() -> Pj.Link:
  Pj.Link{cv(), "CV"}

def facts() -> List<&2, Fact>:
  [Fact{"Twelve years of software engineering, since 2014. CTO of RDATA since 2016: he moved XPSOasis from PHP to Haskell and runs its NixOS infrastructure, automated deployments, PostgreSQL and backups.",
     [cv.link(), Pj.at("xpsoasis.org")]},
   Fact{"Nix at work: at FPComplete (2022-23) he kept and modernized Simspace's Nix infrastructure (flakes, haskell.nix, Cachix binary caching); at Tontine Trust (2025) he built the deploy-rs pipeline across development, staging and production.",
     [cv.link()]},
   Fact{"Release engineering, shown whole: cuda-release-lab takes CUDA releases from NVIDIA's manifests to a signed Nix binary cache on nine local NixOS VMs, with 73 proved laws and eight failure drills.",
     [Pj.at("cuda-release-lab.hhefesto.dev"), Pj.gh("cuda-release-lab")]},
   Fact{"Merged upstream: Ekala's corepkgs (GHC 9.10.3's binary distribution and its musl build) and haskell-pkgs (haskell-language-server), hasufell/stack2cabal (a Nix flake), Bend's own CLI. Core developer of Telomare since 2020.",
     [Pj.Link{"https://github.com/ekala-project/corepkgs/pull/178", "corepkgs #178"},
      Pj.Link{"https://github.com/ekala-project/corepkgs/pull/180", "corepkgs #180"},
      Pj.Link{"https://github.com/ekala-project/haskell-pkgs/pull/4", "haskell-pkgs #4"},
      Pj.Link{"https://github.com/hasufell/stack2cabal/pull/43", "stack2cabal #43"},
      Pj.Link{"https://github.com/bendlang/bend/pull/2122", "bend #2122"},
      Pj.Link{"https://github.com/Stand-In-Language/stand-in-language", "Telomare"}]},
   Fact{"Verified software: what a program must do, stated as laws in Bend and proved, in ana (a language model), El cubo de Leo (an optimal cube solver), bend-frp (the library this page runs on) and this page's own booking logic, whose proofs are checked again by BendTT, a kernel with a proof in Lean (nix flake check).",
     [Pj.at("ana.hhefesto.dev"), Pj.at("elcubodeleo.hhefesto.dev"), Pj.gh("bend-frp"), Pj.gh("hhefesto.com")]},
   Fact{"GPU software: ana, a 115-million-parameter language model with a CUDA/cuBLAS training backend, shipped to rented GPUs as prebuilt Nix closures so that nothing compiles on paid time.",
     [Pj.at("ana.hhefesto.dev"), Pj.gh("ana"), cv.link()]},
   Fact{"Agentic engineering: mugen, an AI agent harness he wrote in Bend 2 after Victor Taelin's UniiChat (tools, subagents, goals, a memory that never ends); bendbis and Telomare from its laws, where a model builds an implementation from laws alone and proofs and hidden tests judge it.",
     [Pj.gh("mugen"), Pj.at("bendbis.hhefesto.dev"), Pj.at("telomare-laws.hhefesto.dev")]},
   Fact{"Mathematics: third place at the Concurso Interuniversitario Iberoamericano de Matemáticas (2013), honorable mention at the Mexican National Mathematics Olympiad, three ACM-ICPC regionals; Computer Engineering and Applied Mathematics at ITAM.",
     [cv.link()]},
   Fact{"He works with others in the open: he mentored two Haskell contributors to Telomare and trained RDATA's developers in Haskell, and works with Los Alamos National Laboratory on AI-assisted XPS fitting. What clients and colleagues say is on LinkedIn, under Recommendations.",
     [Pj.Link{linkedin(), "LinkedIn"}, cv.link()]},
   Fact{"Denver, Colorado; a U.S. and Mexican citizen, so no U.S. visa sponsorship is needed; native English and Spanish; open to fully remote roles.",
     [cv.link()]}]
