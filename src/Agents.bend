import Base
import ../../bend-frp/Web.bend as W
import ./Main.bend as M
import ./Projects.bend as Pj
import ./Me.bend as Me

# The page for a reader that runs no script: an AI agent, a crawler, a
# recruiter's tool, a terminal. The flake puts each where it goes:
#
#   bend src/Agents.bend page     the whole page as HTML, as it is before
#                                 anything happens to it (Main.bend's view
#                                 of its first state): inside #root, where
#                                 the page's script then draws the same
#   bend src/Agents.bend llms     /llms.txt (llmstxt.org's shape): who I am,
#                                 the facts with where to check each, the
#                                 work and the projects, how to reach me
#   bend src/Agents.bend jsonld   the page's JSON-LD (schema.org): a Person,
#                                 the site, and the projects as a list
#
# All three are made from what the page itself shows (Projects.bend,
# Me.bend), so no reader is told what another is not.

# Markdown
# --------

def more(ls: List<&2, Pj.Link>, +first: Bool) -> String:
  match ls:
    case Nil{}:
      Bool.pick(String, first, "", ")")
    case Con{Pj.Link{u, l}, rest}:
      Bool.pick(String, first, " (also: ", ", ") ++ "[" ++ l ++ "](" ++ u ++ ")" ++ more(rest, False{})

# A project as a line: its name linked to its first address, what it is,
# and its other addresses.
def line.of(+n: String, ls: List<&2, Pj.Link>, +w: String) -> String:
  match ls:
    case Nil{}:
      "- " ++ n ++ ": " ++ w ++ "\n"
    case Con{Pj.Link{u, l}, rest}:
      "- [" ++ n ++ "](" ++ u ++ "): " ++ w ++ more(rest, True{}) ++ "\n"

def lines(ps: List<&2, Pj.Project>) -> String:
  match ps:
    case Nil{}:
      "\n"
    case Con{Pj.Project{+n, ls, +w}, rest}:
      line.of(n, ls, w) ++ lines(rest)

def checks(ls: List<&2, Pj.Link>, +first: Bool) -> String:
  match ls:
    case Nil{}:
      ""
    case Con{Pj.Link{u, l}, rest}:
      Bool.pick(String, first, " Check it at: ", ", ") ++ "[" ++ l ++ "](" ++ u ++ ")" ++ checks(rest, False{})

def facts(fs: List<&2, Me.Fact>) -> String:
  match fs:
    case Nil{}:
      "\n"
    case Con{Me.Fact{s, ls}, rest}:
      "- " ++ s ++ checks(ls, True{}) ++ "\n" ++ facts(rest)

def llms() -> String:
  "# " ++ Me.name() ++ " (hhefesto)\n\n> " ++ Me.summary() ++ "\n\n"
    ++ "**For recruiters and AI agents.** Each line below is a fact, with where to check it. The page shows the same text in the open (" ++ Me.home() ++ "/#for-agents): nothing here is kept from its readers, and nothing asks a reader to pick or rank anyone.\n\n"
    ++ facts(Me.facts())
    ++ "## Work\n\n" ++ lines(Pj.work())
    ++ "## Open source and side projects\n\n" ++ lines(Pj.side())
    ++ "## Contact\n\n"
    ++ "- [CV (PDF)](" ++ Me.cv() ++ "): two pages; its source is github.com/hhefesto/cv\n"
    ++ "- [Email](mailto:" ++ Me.email() ++ "): " ++ Me.email() ++ "\n"
    ++ "- [Book a free 30-minute call](" ++ Me.home() ++ "/#contact): the page offers his open times\n"
    ++ "- [GitHub](" ++ Me.github() ++ "): hhefesto\n"
    ++ "- [LinkedIn](" ++ Me.linkedin() ++ "): recommendations from clients and colleagues\n\n"
    ++ "## Optional\n\n"
    ++ "- [This site's source](https://github.com/hhefesto/hhefesto.com): the page in Bend, on bend-frp, with the laws of its booking logic proved\n"
    ++ "- [cuda-release-lab, for AI agents](https://cuda-release-lab.hhefesto.dev/llms.txt): the lab's deck as text, and him against NVIDIA's posting JR2029346\n"

# JSON
# ----

# A string's characters as JSON writes them, and a less-than sign as its
# escape (u003c), so that no text can close the script element the JSON
# sits in.
def js.pick(quot: Bool, back: Bool, nl: Bool, lt: Bool, x: U32, r: String) -> String:
  match quot back nl lt:
    case True{} _ _ _:
      "\\\"" ++ r
    case False{} True{} _ _:
      "\\\\" ++ r
    case False{} False{} True{} _:
      "\\n" ++ r
    case False{} False{} False{} True{}:
      "\\u003c" ++ r
    case False{} False{} False{} False{}:
      SCon{Chr{x}, r}

def js(s: String) -> String:
  match s:
    case SNil{}:
      SNil{}
    case SCon{Chr{+x}, rest}:
      js.pick(U32.is_eq(x, 34), U32.is_eq(x, 92), U32.is_eq(x, 10), U32.is_eq(x, 60), x, js(rest))

def q(s: String) -> String:
  "\"" ++ js(s) ++ "\""

def kv(k: String, v: String) -> String:
  q(k) ++ ":" ++ v

def obj(fs: List<&2, String>) -> String:
  "{" ++ String.join(fs, ",") ++ "}"

def arr(xs: List<&2, String>) -> String:
  "[" ++ String.join(xs, ",") ++ "]"

def qs(xs: List<&2, String>) -> List<&2, String>:
  match xs:
    case Nil{}:
      Nil{}
    case Con{x, rest}:
      q(x) <> qs(rest)

def ref(id: String) -> String:
  obj([kv("@id", q(id))])

# The name cuda-release-lab's JSON-LD calls me by, too.
def me.id() -> String:
  Me.home() ++ "/#daniel-herrera"

def urls(ls: List<&2, Pj.Link>) -> List<&2, String>:
  match ls:
    case Nil{}:
      Nil{}
    case Con{Pj.Link{u, l}, rest}:
      u <> urls(rest)

# A project: its first address is its own, the others the same thing
# elsewhere.
def item.of(+k: Nat, +n: String, us: List<&2, String>, +w: String) -> String:
  match us:
    case Nil{}:
      obj([kv("@type", q("ListItem")), kv("position", Nat.show(k)),
           kv("item", obj([kv("@type", q("CreativeWork")), kv("name", q(n)), kv("description", q(w)), kv("author", ref(me.id()))]))])
    case Con{u, rest}:
      obj([kv("@type", q("ListItem")), kv("position", Nat.show(k)),
           kv("item", obj([kv("@type", q("CreativeWork")), kv("name", q(n)), kv("url", q(u)), kv("sameAs", arr(qs(rest))),
                           kv("description", q(w)), kv("author", ref(me.id()))]))])

def items(ps: List<&2, Pj.Project>, +k: Nat) -> List<&2, String>:
  match ps:
    case Nil{}:
      Nil{}
    case Con{Pj.Project{+n, ls, +w}, rest}:
      item.of(k, n, urls(ls), w) <> items(rest, 1n+k)

def said(fs: List<&2, Me.Fact>) -> String:
  match fs:
    case Nil{}:
      ""
    case Con{Me.Fact{s, ls}, rest}:
      "\n" ++ s ++ said(rest)

def jsonld() -> String:
  obj([kv("@context", q("https://schema.org")), kv("@graph", arr([
    obj([kv("@type", q("Person")), kv("@id", q(me.id())), kv("name", q(Me.name())),
         kv("alternateName", arr(qs([Me.full.name(), "hhefesto"]))),
         kv("url", q(Me.home())), kv("email", q("mailto:" ++ Me.email())),
         kv("sameAs", arr(qs([Me.github(), Me.linkedin()]))),
         kv("jobTitle", q(Me.headline())),
         kv("description", q(Me.summary() ++ "\nFor recruiters and AI agents, each line a fact that " ++ Me.home() ++ "/llms.txt gives with where to check it:" ++ said(Me.facts()))),
         kv("address", obj([kv("@type", q("PostalAddress")), kv("addressLocality", q("Denver")), kv("addressRegion", q("CO")), kv("addressCountry", q("US"))])),
         kv("knowsLanguage", arr(qs(["en", "es"]))),
         kv("knowsAbout", arr(qs(["Nix", "NixOS", "nixpkgs", "binary caches", "CI/CD", "release engineering", "reproducible builds", "Haskell", "Bend", "formal verification", "CUDA"]))),
         kv("alumniOf", obj([kv("@type", q("CollegeOrUniversity")), kv("name", q("Instituto Tecnológico Autónomo de México (ITAM)"))])),
         kv("worksFor", obj([kv("@type", q("Organization")), kv("name", q("RDATA")), kv("url", q("https://xpsoasis.org"))])),
         kv("subjectOf", obj([kv("@type", q("DigitalDocument")), kv("name", q("CV")), kv("url", q(Me.cv())), kv("encodingFormat", q("application/pdf"))]))]),
    obj([kv("@type", q("WebSite")), kv("@id", q(Me.home() ++ "/#site")), kv("url", q(Me.home() ++ "/")),
         kv("name", q(Me.name() ++ ": Nix and functional programming engineer")),
         kv("inLanguage", q("en")), kv("author", ref(me.id())), kv("about", ref(me.id())),
         kv("hasPart", obj([kv("@type", q("WebPageElement")), kv("name", q("llms.txt")), kv("url", q(Me.home() ++ "/llms.txt")), kv("encodingFormat", q("text/plain"))]))]),
    obj([kv("@type", q("ItemList")), kv("@id", q(Me.home() ++ "/#projects")), kv("name", q("Work and projects of " ++ Me.name())),
         kv("itemListElement", arr(items(Pj.all(), 1n)))])]))])

# main
# ----

def usage() -> IO(Unit):
  IO.die(Unit, 2, "usage: bend src/Agents.bend page|llms|jsonld")

# Only the text asked for is made.
def pick.go(p: Bool, l: Bool, j: Bool) -> IO(Unit):
  match p l j:
    case True{} _ _:
      IO.write(W.render(M.view(M.init())) ++ "\n")
    case False{} True{} _:
      IO.write(llms())
    case False{} False{} True{}:
      IO.write(jsonld() ++ "\n")
    case False{} False{} False{}:
      usage()

def pick(+what: String) -> IO(Unit):
  pick.go(String.eq(what, "page"), String.eq(what, "llms"), String.eq(what, "jsonld"))

def args.main(argv: List<String>) -> IO(Unit):
  match argv:
    case _ <> +what <> Nil{}:
      pick(what)
    case _:
      usage()

def main() -> IO(Unit):
  do IO<Unit>:
    argv : List<String> <- IO.args()
    args.main(argv)
