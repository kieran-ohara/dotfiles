# Good CLAUDE.md Files Earn Every Line

A good CLAUDE.md is short, plainly worded, and holds only what every session
needs and Claude could not work out for itself; everything else belongs in a
mechanism that loads on demand or enforces deterministically.

Anthropic's current documentation sets an explicit target of **under 200 lines
per file**, says procedures belong in skills, file-specific guidance in
path-scoped rules, and zero-exception rules in hooks or deny rules, and now
lists capitalised emphasis as outdated advice.

The measured evidence supports a narrower version of that story. It shows
agents do act on what these files say, that the cost of a file comes from the
agent obeying it (about 20% more cost in the largest study), and that per-rule
compliance of roughly 72-86% compounds so that a session obeying every
applicable rule is the exception.

It does not show that file length by itself reduces adherence: the one
controlled test in Claude Code found no effect of size or position. The claim
that "long files get ignored" is therefore vendor guidance and practitioner
consensus, not a measured result. Almost none of the evidence concerns a
user-level `~/.claude/CLAUDE.md`: no study, no mined dataset and no
practitioner write-up examines one, and Anthropic describes it only as
"personal preferences for all projects".

For a roughly 700-line global file, the best-supported moves are relocating
content that most sessions do not need, converting the few mechanical
zero-exception rules to tooling, and softening emphasis; the weakest-supported
move would be pushing always-relevant guidelines such as TDD rules into skills,
where the available measurements show they often fail to load.

## Anthropic asks for under 200 lines of what every session needs

Anthropic's position is consistent across three documentation pages and a June
2026 blog post: "target under 200 lines per CLAUDE.md file. Longer files
consume more context and reduce adherence" ([Memory
docs](https://code.claude.com/docs/en/memory)).

The stated mechanism is attention, not window size: the file loads into every
session, so "every line in it takes a little of Claude's attention on *every*
task, whether it's relevant or not" ([Best
practices](https://code.claude.com/docs/en/best-practices)).

Anthropic publishes no measurement behind the adherence claim and no token
target; the claim is asserted, not quantified. The product warns at startup
when a file exceeds the recommended length, and also when files that are each
within it add up past an undisclosed combined limit ([Memory
docs](https://code.claude.com/docs/en/memory)).

The inclusion test has two halves. The file "works best when it only holds what
Claude couldn't work out from the code itself", and it should hold "facts
Claude should hold in every session"; an entry that "is a multi-step procedure
or only matters for one part of the codebase" should move "to a skill or a
path-scoped rule instead" ([Best
practices](https://code.claude.com/docs/en/best-practices); [Memory
docs](https://code.claude.com/docs/en/memory)).

Entries are earned by repetition: add one when "Claude makes the same mistake a
second time" or you type the same correction twice ([Memory
docs](https://code.claude.com/docs/en/memory)). Anthropic's own model file is
11 terse lines under three headers ([Best
practices](https://code.claude.com/docs/en/best-practices)).

The file is also explicitly not an enforcement layer. Its content "is delivered
as a user message after the system prompt", and "there's no guarantee of strict
compliance, especially for vague or conflicting instructions" ([Memory
docs](https://code.claude.com/docs/en/memory)). "CLAUDE.md is for guidelines,
and Claude is allowed to decide a guideline doesn't apply"; anything that "has
to happen every time" should be "a hook, a deny rule, or a managed setting"
([Best practices](https://code.claude.com/docs/en/best-practices)).

## Measurement shows obedience has a price, but not that length hurts

The controlled studies of 2026 agree on two things and neither is "long files
are ignored". First, agents follow the file. In the largest study (ETH Zurich,
Claude Code with Sonnet 4.5 plus Codex and Qwen Code, 438 Python tasks), a tool
named in the context file was used 1.6 times per task against under 0.01 when
unnamed ([Gloaguen et al.](https://arxiv.org/html/2602.11988)).

Second, obedience costs. Developer-written files added about 3.3 steps and up
to 19% cost per task, LLM-generated ones 20-23%, because the agent ran more
tests, explored more and reasoned more, while task success did not change
significantly in either direction ([Gloaguen et
al.](https://arxiv.org/html/2602.11988)).

The authors' conclusion is that files should state minimal requirements and are
useful mainly for non-standard practices. A smaller study on Codex found the
opposite sign on cost (28.6% lower median runtime), measured differently and
unreconciled ([Lulla et al.](https://arxiv.org/abs/2601.20404)). These
benchmarks score hidden tests passing; they cannot see whether the agent used
your commit style or test conventions, which is the whole purpose of a
preferences file.

On length itself the evidence cuts against the consensus. A factorial study of
1,650 Claude Code sessions on Sonnet 4.6 varied file size, instruction
position, file architecture and contradictions in adjacent files, and found
**no detectable effect from any of them**, with Bayesian support for the null
on size and contradictions ([McMillan](https://arxiv.org/abs/2605.10039)).

What did move compliance was the session: each additional function the agent
generated lowered the odds of compliance by about 5.6%. ETH likewise found "no
clear correlation" between file length and success or cost ([Gloaguen et
al.](https://arxiv.org/html/2602.11988)).

The limit of McMillan's result is that it probed one trivial annotation rule,
read at abstract level with the tested size range unknown. It shows surrounding
bulk did not hurt one rule; it does not show that a file of several hundred
judgement-heavy rules behaves like a short one.

The stronger argument for fewer rules is compounding. Across twelve frontier
models, rule-level compliance in coding harnesses ran 72-86%, dropping 3.6-7.4
points for rules that oppose the model's default behaviour
([Harness-IF](https://arxiv.org/abs/2608.11727)).

In OctoBench, per-check pass rates of 80-86% translated to only 10-28% of tasks
passing every check at about 33 checks each
([OctoBench](https://arxiv.org/html/2601.10343v2)).

The keyword-inclusion benchmark behind the "150 instructions" folklore shows
the same shape on 2025 models - near-perfect at 100 instructions, 43-69% at
500, with failures as silent omissions - but its instructions are far simpler
than coding rules and its models are superseded
([IFScale](https://arxiv.org/html/2507.11538v1)). No study varies the number
of realistic coding rules in a file and measures per-rule compliance.


| Claim | Standing | Basis |
|---|---|---|
| Agents act on what the file says | Measured | ETH tool-usage data |
| Instructions that ask for more process cost steps and money | Measured, one contrary small study | ETH; Lulla et al. |
| Repository overviews and derivable content do not help | Measured; Anthropic docs agree | ETH; Best practices |
| Following every rule in one session is unlikely once many apply | Measured on mechanical checks | OctoBench; Harness-IF |
| Rules drop out as a session lengthens | Measured, exploratory | McMillan |
| Longer files reduce adherence | Asserted by Anthropic; one controlled null | Memory docs vs McMillan |
| A 150-200 instruction budget | Folklore extrapolated from one 2025 benchmark | IFScale via HumanLayer |
| Capitals and MUST cause over-application | Vendor statement, no data | Best practices; Prompting guide |
| Plain "do Y" beats "never X without Y" | One study, one rule | Tsuchida et al. |
| Explaining the reason helps | Anthropic advice; mixed in the one test | Prompting guide vs Tsuchida et al. |
| Guidelines in skills often do not load | Two small practitioner evals | Vercel; Codeminer42 |

## Each mechanism trades guaranteed presence for lower load

Only three things put prose in context on every request: CLAUDE.md files at or
above the launch directory with all their imports, rules files without a
`paths` field, and the active output style ([Extend Claude
Code](https://code.claude.com/docs/en/features-overview)). The rest is deferred
or costs nothing.


| Mechanism | Loads | Suits | Caveat |
|---|---|---|---|
| `~/.claude/CLAUDE.md` and `@` imports | Every session, every repo, and every non-built-in subagent | Short preferences that apply everywhere | Imports "don't reduce its context cost" |
| CLAUDE.md in an ancestor directory | At launch, only for sessions started beneath it | One client's or one tree's conventions | Can suppress a repo's AGENTS.md under default settings |
| `~/.claude/rules/*.md` with `paths:` | When Claude reads or writes a matching file | Language- or file-type rules | Absent while planning and after compaction; four loader bugs in 2026 |
| Skill | Description always; body on invocation | Procedures, occasional reference | Model often fails to invoke |
| Hook, deny rule, lint | No context | Mechanical rules with zero exceptions | Misfires; keep the set small |
| Output style | Every request, in the system prompt | How responses read | No evidence it is followed better |


Imports are organisation only: "imported files load together with the CLAUDE.md
that imports them" ([Memory docs](https://code.claude.com/docs/en/memory)). An
unscoped file in `~/.claude/rules/` is the same. Files are concatenated, not
overridden, and where two disagree "Claude may pick one arbitrarily" - a user
file does not lose to a project file by rule ([Memory
docs](https://code.claude.com/docs/en/memory)).

The hierarchy offers one clean fit for directory-specific content. Claude Code
loads CLAUDE.md from "your current working directory and every directory above
it" ([Memory docs](https://code.claude.com/docs/en/memory)), so a file in a
client's parent directory loads for every session under that tree and nowhere
else, without touching the client's repositories. User-level path globs resolve
    against the session's working directory, so they scope by file type, not by
    which tree you are in ([Memory
    docs](https://code.claude.com/docs/en/memory)). That the ancestor walk
    continues above the git root rests on the docs' unqualified wording and was
    not tested.

User-level path-scoped rules are documented and reported working since
mid-2026, after a year of defects: `paths:` ignored in user rules until March
([issue 21858](https://github.com/anthropics/claude-code/issues/21858)), scoped
rules loading globally until version 2.1.326 in November ([issue
16299](https://github.com/anthropics/claude-code/issues/16299)). They fire on
file reads and writes, never on tasks such as committing, so git and pull
request conventions cannot be path-scoped. Verify on the installed version with
`/context all` or an `InstructionsLoaded` hook.

Skills are where official guidance and field evidence conflict most. Anthropic
says "procedures belong in skills" and reference material "Claude needs
sometimes" belongs there ([Steering Claude
Code](https://claude.com/blog/steering-claude-code-skills-hooks-rules-subagents-and-more);
[Extend Claude Code](https://code.claude.com/docs/en/features-overview)). But
Vercel's evals found a skill "was never invoked in 56% of eval cases" while the
same knowledge in an always-on file scored 100%
([Vercel](https://vercel.com/blog/agents-md-outperforms-skills-in-our-agent-evals)),
and a Claude Code test on Opus 4.6 saw plain skills invoked in 1 of 15
multi-turn runs, rising to 5 of 15 with a one-line CLAUDE.md pointer
([Codeminer42](https://blog.codeminer42.com/stop-putting-best-practices-in-skills/)).
Both are small, pre-date current models, and Anthropic's docs concede that
skills "may not trigger correctly" ([Extend Claude
Code](https://code.claude.com/docs/en/features-overview)). The reconciliation
both sides reach: skills for procedures the user triggers, always-on context
for guidelines that must shape work nobody explicitly asked for. Skill
    descriptions also share a listing budget of 1% of the context window, with
    least-invoked descriptions dropped first ([Skills
    docs](https://code.claude.com/docs/en/skills)) - a real constraint for
    anyone already carrying many plugin skills.

For enforcement, the docs' worked examples convert "always run the formatter"
to a `PostToolUse` hook and "don't touch the migrations folder" to a
`PreToolUse` hook, then warn against overdoing it: "a hook is for a rule with
*zero* exceptions", and at forty hooks "most are probably preferences that
Claude could have weighed on its own" ([Best
practices](https://code.claude.com/docs/en/best-practices)). Practitioners add
"never send an LLM to do a linter's job"
([HumanLayer](https://www.humanlayer.dev/blog/writing-a-good-claude-md)). One
setting matters for anyone with their own commit and pull request rules:
Anthropic says to turn off the built-in ones with `includeGitInstructions`,
since otherwise two instruction sets compete ([Memory
docs](https://code.claude.com/docs/en/memory)).

## Plain imperative wording beats emphasis, on thin evidence

Anthropic reversed itself on emphasis. Its current table of advice to stop
following includes "Add IMPORTANT or ALL CAPS to instructions Claude keeps
missing", because "current ones follow a plainly worded line, and piling on
emphasis mostly makes Claude over-apply the rule" ([Best
practices](https://code.claude.com/docs/en/best-practices)); the prompting
guide says to replace "CRITICAL: You MUST" with normal phrasing ([Prompting
best
practices](https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/claude-prompting-best-practices)).
This is a vendor statement about over-triggering with no published data, and no
controlled experiment on capitals or bold in context files exists. `/doctor
prompt-audit` flags "instructions that were written for older models" and
covers `~/.claude/` ([Memory docs](https://code.claude.com/docs/en/memory)).

The single controlled wording study on current Claude models wrote one rule
four ways. Plain prescriptive phrasing was followed 78.0% of the time on Opus 5
and 71.6% on Sonnet 5; "Never ... without ..." scored 70.7% and **17.3%**; "If
..., then ..." scored 64.2% and 35.6% ([Tsuchida et
al.](https://arxiv.org/html/2611.04367)). Adding a "because" clause made no
difference on Opus 5 and cost 22 points on Sonnet 5, which conflicts with
Anthropic's advice that explaining motivation helps. The study used one
mechanical marker rule, one text per style and end-of-file placement, so it
shows direction only; a reason plausibly helps a model judge when a rule
applies, which a rote marker cannot reward. A second-hand report of another
study found negative constraints the only individually helpful rule type on
SWE-bench
([agentpatterns.ai](https://agentpatterns.ai/instructions/guardrails-beat-guidance-coding-agents/)),
so polarity is unsettled. The practitioner position that survives both is
Shankar's: a prohibition should name the alternative
([sshh.io](https://blog.sshh.io/p/how-i-use-every-claude-code-feature)).

The remaining wording advice is uncontested and unmeasured. Write instructions
"concrete enough to verify", group them "under markdown headers and bullets",
and remove contradictions ([Memory
docs](https://code.claude.com/docs/en/memory)). Code examples inside the file
are disputed - Anthropic's prompting guide calls examples reliable steering,
HumanLayer says "prefer pointers to copies" - and nobody has tested whether
good/bad examples improve compliance with the rule beside them. Anthropic's own
resolution is by location: a terse rule in CLAUDE.md, the full style guide in a
skill ([Extend Claude
Code](https://code.claude.com/docs/en/features-overview)).

## Files accrete; the discipline is deletion

Every source names the same failure: a rule is added after each mistake and
nothing is removed. Mined repositories confirm it - the median CLAUDE.md commit
adds 57 words and deletes under 15 ([Chatlatanagulchai et
al.](https://arxiv.org/html/2511.12884v1)), and instruction additions outnumber
removals 78 to 23 in annotated AGENTS.md histories ([Mohsenimofidi et
al.](https://arxiv.org/html/2510.21413v4)). Thoughtworks lists "agent
instruction bloat" under Caution ([Thoughtworks
Radar](https://www.thoughtworks.com/en-sg/radar/techniques/agent-instruction-bloat)).
Adding after a mistake is endorsed by Anthropic and practitioners alike; adding
without pruning is the anti-pattern. Anthropic now frames maintenance as
"mostly removing lines" and says to "review changes to it like code" ([Best
practices](https://code.claude.com/docs/en/best-practices); [Steering Claude
Code](https://claude.com/blog/steering-claude-code-skills-hooks-rules-subagents-and-more)).

The other named anti-patterns have uneven support. Auto-generated files are the
best measured: they trail developer-written ones by about four points of task
success (p = 0.038) and mostly restate what the repository already says
([Gloaguen et al.](https://arxiv.org/html/2602.11988)) - a finding about
content, so a hand-written file full of default behaviour should fare no
better. Stale rules for older models, rules a linter could enforce, and
task-specific material loaded everywhere are practitioner consensus.
Contradictions are warned against by Anthropic yet produced no measurable
effect in McMillan's narrow test. The test for a stale rule is whether the
current model still makes the mistake without it, and the only method anyone
offers is to remove it and watch.

## What the evidence leaves open for a 700-line global file

Every study and nearly every guide concerns repository files. A global file
differs in ways that pull both directions: it loads in every repository and
into subagents, which makes irrelevant content more expensive, but it consists
of behavioural preferences against the model's defaults - the content the
studies find valuable and benchmarks cannot score. Mined repository CLAUDE.md
files average 287 lines ([Mohsenimofidi et
al.](https://arxiv.org/html/2510.21413v4)), but those are mostly commands and
architecture, a different kind of document.

Applying the sources to the file described is inference, not anything a source
states. Development principles, code-comment rules, answering style and banned
phrases apply everywhere and are the non-lintable personal preferences
practitioners endorse keeping. The detailed TDD and testing rules are
guidelines that must apply unprompted, so the skill-invocation evidence argues
for keeping them always-on and shortening them; whether their worked code
    examples pay for their lines is untested. TypeScript rules are the standard
    case for a path-scoped rule, with the caveat that they vanish while
    planning. One client's conventions fit a CLAUDE.md in that client's parent
    directory. Git and pull request conventions are task-triggered, so they
    stay always-on or become skills with a pointer line, and they currently
    compete with the harness's built-in git instructions. Occasional topics
    (PDF tooling, flashcards) are the low-risk skill candidates. Mechanical
    zero-exception rules - commit-message format, which credential wrapper a
    command uses, braces and dynamic imports - are candidates for hooks or
    lint, within Anthropic's warning to keep that set small.

## Conclusion

The sources converge on a test for each line more than on a number: does every
session need this, would the model get it wrong without it, and can it tolerate
being followed most of the time? Lines failing the first move to a scoped file
or skill; lines failing the second are deleted; lines failing the third become
tooling. The 200-line target is Anthropic's proxy for that test, not an
empirically located cliff, and the one controlled study suggests a rule's fate
depends less on the file's size than on how many other rules apply at once and
how far into the session it comes due.

That shifts what evaluating a large global file should measure. Line count is
the cheap metric; the informative ones are how many rules bear on a typical
task, how many still oppose what the current model does unprompted, and which
have actually been broken recently. None of the published work can answer those
for a personal file, so the reader's own sessions are the only available
    dataset: `/context all` and `/doctor prompt-audit` for what loads and what
    is stale, and deliberate removal for what still matters.
