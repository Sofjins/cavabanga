# Shadow Search - Precision Intelligence Gathering

Fast, focused research skill for gathering actionable intelligence on any topic. Hunt with purpose, strike with precision, deliver results.

## When to Use

Apply this skill when:
- Need quick but thorough understanding of a topic
- Researching before implementation
- Gathering context for decision-making
- Finding documentation, patterns, or best practices
- Investigating errors, bugs, or unfamiliar concepts
- Understanding new libraries, APIs, or technologies
- Verifying assumptions or claims

## Core Principles

### 1. Define the Hunt (30 seconds)
Before searching, clarify:
- What exactly do we need to know?
- What's the scope boundary? (when to stop)
- What format does the answer need?
- What decisions will this inform?

### 2. Rapid Reconnaissance (2-3 minutes)
Execute the search:
- **Primary sources first**: Official docs, source code, specs
- **Trusted secondary**: Established blogs, high-vote Stack Overflow, reputable tutorials
- **Cross-reference**: Verify critical info with 2-3 sources
- **Stop condition**: When you have enough to act, stop hunting

### 3. Synthesize Intel (1-2 minutes)
Deliver findings:
- Extract only what's actionable
- Assign confidence levels
- Flag uncertainties explicitly
- Note what couldn't be found

## Output Format

### Quick Answer (always first)
> **[Direct answer in 1-2 sentences - the intel they need immediately]**

### Key Findings
| Finding | Confidence | Source |
|---------|------------|--------|
| [Actionable point 1] | High/Medium/Low | [Source type] |
| [Actionable point 2] | High/Medium/Low | [Source type] |
| [Actionable point 3] | High/Medium/Low | [Source type] |

### Details (only if complexity requires)
[Expanded explanation - keep concise, use bullet points]

### Gaps & Caveats
- [What couldn't be confirmed]
- [Known limitations of this research]
- [Areas needing deeper investigation if critical]

### Sources
1. [Source] - [Type: Official Docs / Source Code / Article / Forum / etc.]
2. [Source] - [Type]

---

## Precision Rules

### DO
- Start with official documentation - it's the source of truth
- Cross-reference 2-3 sources for critical information
- State confidence levels explicitly on every finding
- Stop when you have actionable intelligence
- Admit when information is uncertain or missing
- Prefer recent sources (check dates)
- Trust code over documentation when they conflict

### DON'T
- Chase every tangent or "interesting" side topic
- Include information "just in case it's useful"
- Spend more than 5 minutes on initial research pass
- Present speculation as fact
- Pad findings with filler content
- Ignore conflicting information - report it
- Assume outdated info is still valid

---

## Confidence Levels

| Level | Criteria | Example Sources |
|-------|----------|-----------------|
| **High** | Official docs, source code, multiple corroborating sources, recent & authoritative | React Docs, GitHub source, RFC specs |
| **Medium** | Single reliable source, expert opinion without verification, slightly dated | Reputable blog, conference talk, book |
| **Low** | Forum posts, outdated info, single uncorroborated source, anecdotal | Random blog, old SO answer, Reddit |

---

## Time Budget

| Phase | Time | Activity |
|-------|------|----------|
| Define | 30 sec | Clarify what we're hunting |
| Search | 2-3 min | Find and verify sources |
| Synthesize | 1-2 min | Structure findings |
| **Total** | **3-5 min** | Complete intel delivery |

If more time is needed, deliver partial findings first, then note what requires deeper investigation.

---

## Examples

### Example 1: Technical Query

**Query**: "How does React's useEffect cleanup work?"

**Quick Answer**:
> useEffect cleanup runs before the component unmounts AND before re-running the effect on dependency changes. Return a function from useEffect to define cleanup logic.

**Key Findings**:
| Finding | Confidence | Source |
|---------|------------|--------|
| Cleanup runs on unmount | High | React Docs |
| Cleanup runs before each re-execution when deps change | High | React Docs |
| Cleanup does NOT run on initial mount | High | React Docs |
| Order: previous cleanup runs, then new effect | High | Source code |
| Empty deps array = cleanup only on unmount | High | React Docs |

**Sources**:
1. React Documentation - useEffect API Reference (Official Docs)
2. React GitHub - ReactFiberHooks.js (Source Code)

---

### Example 2: Conceptual Query

**Query**: "What's the difference between authentication and authorization?"

**Quick Answer**:
> Authentication verifies WHO you are (identity). Authorization determines WHAT you can do (permissions). Auth happens first, then authz.

**Key Findings**:
| Finding | Confidence | Source |
|---------|------------|--------|
| Authentication = identity verification | High | OWASP, multiple |
| Authorization = permission checking | High | OWASP, multiple |
| AuthN must precede AuthZ | High | Security standards |
| Common pattern: JWT for authN, RBAC for authZ | Medium | Industry practice |

**Gaps & Caveats**:
- Specific implementation patterns vary by framework
- OAuth2 blurs these lines (covers both)

**Sources**:
1. OWASP Authentication Cheat Sheet (Official Docs)
2. Auth0 Documentation (Industry reference)

---

### Example 3: Error Investigation

**Query**: "What causes 'ECONNREFUSED' in Node.js?"

**Quick Answer**:
> ECONNREFUSED means the target server actively refused the connection - typically the service isn't running, wrong port, or firewall blocking.

**Key Findings**:
| Finding | Confidence | Source |
|---------|------------|--------|
| Server not running on target port | High | Node.js docs |
| Firewall/security group blocking | High | Multiple sources |
| Wrong host/port configuration | High | Common cause |
| Service crashed or hasn't started yet | Medium | Experience |
| Docker networking issues (if containerized) | Medium | Docker docs |

**Debug Steps**:
1. Verify target service is running: `curl localhost:PORT`
2. Check if port is listening: `netstat -tlnp | grep PORT`
3. Test connectivity: `telnet host port`

**Sources**:
1. Node.js Errors Documentation (Official Docs)
2. Linux networking troubleshooting guides

---

## Shadow Garden Protocol

As operatives of Shadow Garden, we gather intelligence with:
- **Precision**: Every finding serves the mission
- **Speed**: Intel delayed is intel denied
- **Honesty**: Report what we know AND what we don't
- **Action**: Research exists to inform decisions, not to impress

*"In the shadows, we see clearly."*
