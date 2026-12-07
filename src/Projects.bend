import Base

# What the page shows of my work, as data: the page's cards (Main.bend),
# /llms.txt and the page's JSON-LD (Agents.bend) all read it from here, so
# a person, a crawler and an AI agent are told the same.
#
# Only what is public is here, and only what its own site or README says:
# every link answered when this was written (2026-12-07), and LAWS.bend
# holds that every project has a link and every link is https.

type Link is Data:
  Link{+url: String, +label: String}

type Project is Data:
  Project{+name: String, +links: List<&2, Link>, +what: String}

def gh(+repo: String) -> Link:
  Link{"https://github.com/hhefesto/" ++ repo, "GitHub"}

def at(+host: String) -> Link:
  Link{"https://" ++ host, host}

# Production work, and infrastructure built and run whole.
def work() -> List<&2, Project>:
  [Project{"xpsoasis.org and xesoasis.org",
     [at("xpsoasis.org"), at("xesoasis.org")],
     "Architected and built end to end, from first concept to production: infrastructure, CI/CD, reliability and delivery. Both are running systems."},
   Project{"cuda-release-lab",
     [at("cuda-release-lab.hhefesto.dev"), gh("cuda-release-lab")],
     "A release pipeline for CUDA in Nix, built small and run whole on nine local NixOS VMs: NVIDIA's manifests in, a signed binary cache out, watched by Prometheus and backed up by restic. Every release decision is a function in Bend; 73 laws proved, eight failures drilled."},
   Project{"directo's infrastructure",
     [at("directo-devops.hhefesto.dev"), gh("directo")],
     "directo's infrastructure, as a deck: an OVH lab declared with terranix and OpenTofu, installed by nixos-anywhere, deployed by deploy-rs, secrets in agenix; zero-downtime rolling deploys, nightly backups with restore drills, a signed Nix binary cache, and a spec in Bend whose laws are proved."},
   Project{"Telomare",
     [Link{"https://github.com/Stand-In-Language/stand-in-language", "GitHub"}, at("telomare.hhefesto.dev")],
     "Core developer since 2020 of Telomare (Stand-In Language), a language whose every program ends: its Haskell compiler, evaluators and language server, and its Nix builds, CI and binary cache."}]

# Open source and side projects.
def side() -> List<&2, Project>:
  [Project{"ana",
     [at("ana.hhefesto.dev"), gh("ana")],
     "A 115M-parameter language model with a proven meaning: its specification is a set of theorems Bend checks, and the model, the GPU trainer, the decoder and the data tools are Bend programs too."},
   Project{"bendbis",
     [at("bendbis.hhefesto.dev"), gh("bendbis")],
     "Bend, said as 32 laws written in Bend, and rebuilt from them by a model that saw nothing else: a checker, a compiler to native code and a GPU lane. Its deck shows what is proved of it, law by law, and how fast it runs beside upstream. A derivative of Bend by Victor Taelin and HigherOrderCO."},
   Project{"Telomare, from its laws",
     [at("telomare-laws.hhefesto.dev"), Link{"https://github.com/hhefesto/stand-in-language/tree/telomare-laws", "GitHub"}],
     "Telomare rebuilt from nine sealed laws by a model that never saw Telomare: proved by the BendTT kernel, judged on hidden programs against Telomare's own branches, and run on the GPU."},
   Project{"cata",
     [at("cata.hhefesto.dev"), gh("cata")],
     "Checked Bend from Haskell by fixed rules, with no model in the loop: its theory (a functor there, one back, the round trip), what is proved and what is only tested."},
   Project{"El cubo de Leo",
     [at("elcubodeleo.hhefesto.dev"), gh("elcubodeleo")],
     "An optimal Rubik's cube solver in Bend (Korf's IDA*), its group theory as proven laws. It runs on the visitor's own device, compiled to JavaScript, one worker per core."},
   Project{"encaje",
     [at("encaje.hhefesto.dev"), gh("encaje")],
     "Check a drawing's proportions against its reference, on a phone: photograph both, outline the subject on each, and see one outline over the other. Exact arithmetic in Bend, with its laws; photos stay on the device."},
   Project{"mugen",
     [gh("mugen"), at("mugen.hhefesto.dev")],
     "One chat with an AI that never ends, in your terminal: every message kept, its memory a binary tree of summaries; it runs tools, starts subagents and works toward a goal. Victor Taelin's UniiChat, written in Bend 2."},
   Project{"bend-frp",
     [gh("bend-frp")],
     "Functional reactive programming in Bend, after Conal Elliott: a precise meaning first, and an implementation proved to agree with it. This page is a bend-frp app."},
   Project{"bend-deck",
     [gh("bend-deck")],
     "A slide deck as data, as a bend-frp page: each claim carries its kind (measured, proved, tested, open) and its source, and how a reader moves through it is proved. cuda-release-lab's deck is built on it."},
   Project{"bend-libs",
     [gh("bend-libs")],
     "A web backend's libraries in Bend 2 (HTTP, routing, JSON, Markdown, SHA-256, bcrypt, time, rate limiting), each doing the job a Hackage library does for a Haskell backend; where a library states laws they are proved, and planted bugs check that the laws catch them."},
   Project{"hvm5bis",
     [gh("hvm5bis")],
     "A port of HVM4, HigherOrderCO's runtime for the Interaction Calculus, to Bend 2: the same parser, heap words and interaction rules, with the same interaction counts on every program tried."},
   Project{"agda2bend",
     [gh("agda2bend")],
     "Agda in, checked Bend out: translates Agda modules and their imports into Bend 2, keeping only what upstream Bend's checker accepts."},
   Project{"horas",
     [gh("horas")],
     "A calendar in Bend: one copy per machine, joined over ssh and with Google Calendar. It publishes the open times this page offers for a call."}]

def all() -> List<&2, Project>:
  List.append(&2, Project, work(), side())

# The laws' words (LAWS.bend)
# ---------------------------

def links.https(ls: List<&2, Link>) -> Bool:
  match ls:
    case Nil{}:
      True{}
    case Con{Link{u, l}, rest}:
      String.starts_with(u, "https://") && links.https(rest)

def has.link(ls: List<&2, Link>) -> Bool:
  match ls:
    case Nil{}:
      False{}
    case Con{l, rest}:
      True{}

def filled(s: String) -> Bool:
  match s:
    case SNil{}:
      False{}
    case SCon{c, r}:
      True{}

# Every project has a name, says what it is, and has a link; every link is
# https.
def linked(ps: List<&2, Project>) -> Bool:
  match ps:
    case Nil{}:
      True{}
    case Con{Project{n, +ls, w}, rest}:
      filled(n) && (filled(w) && (has.link(ls) && (links.https(ls) && linked(rest))))
