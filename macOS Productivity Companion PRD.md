# Product Requirements Document
## Trailmark — macOS Productivity Companion

**Version:** 0.1 — Product discovery baseline  
**Date:** 2026-12-29  
**Status:** Product direction approved; draft requirements for review; market and feasibility validation outstanding  
**Platform:** Native macOS  
**Product name:** Trailmark

> Make meaningful progress. Enjoy the journey.

---

## 1. Executive summary

Create a premium, native macOS productivity companion that connects intentional daily work with meaningful long-term personal growth. The product begins with a powerful, flexible focus-session experience, then links that experience to daily planning, lightweight task and habit organization, personal journeys, meaningful milestones, and a record of accomplishments.

The application is not merely a Pomodoro timer, a gamified task manager, or a comprehensive personal operating system. Its signature experience is the seamless relationship between **direction → intentional focus → meaningful outcomes → visible personal growth**.

The product should make it easier to start work, maintain and recover concentration, plan within realistic capacity, develop sustainable behaviors, and appreciate progress over time. It should feel premium, quiet, mature, and emotionally rewarding without demanding excessive engagement.

### 1.1 Document authority and interpretation

This PRD consolidates the approved discovery decisions and proposes requirements for the initial product. Requirements marked **P0** are proposed initial-release gates; **P1** are desirable initial-release enhancements that may be deferred to preserve quality; **C** indicates a conditional capability requiring independent feasibility or demand evidence; **Later** indicates deferred direction. These priorities and specific acceptance criteria are author recommendations for review, not a development authorization or a commitment to a fixed release date.

Product direction has been approved through discovery. User demand, competitor differentiation, usability, distribution feasibility, implementation effort, and commercial viability have not yet been validated. This document does not select a technology stack, define system architecture, finalize the visual identity, or instruct development to begin.

## 2. Confirmed product decisions

| Dimension | Approved direction |
| --- | --- |
| Product identity | Premium productivity companion with a sense of adventure |
| Audience | General productivity enthusiasts; initial research may focus on self-directed knowledge workers, creators, and learners |
| Primary platform | Native macOS |
| Product scope | Independent, self-contained, lightweight productivity organization |
| Initial scope | Balanced companion: Today, Focus, Activities, Atlas, and Journal |
| Signature experience | Connection between everyday focus and long-term personal growth |
| Default experience | Today-first, with a direct quick-start path |
| Task management | Lightweight tasks, priorities, dates, subtasks, and optional time estimates |
| Daily planning | Priorities, time estimates, and realistic personal capacity; flexible rather than mandatory |
| Focus techniques | Flexible structured and open-ended focus approaches |
| Adventure experience | Personal Atlas of journeys plus accomplishment Journal |
| Journey structure | Multiple independent journeys, including finite and open-ended pursuits |
| Progression | Meaningful outcomes, real milestones, and visual trails |
| Habits | Supporting personal journeys and consistent behaviors, not the primary product |
| Gamification | Subtle, mature, forgiving, non-punitive |
| Companion | An abstract presence rather than a character that requires care |
| Atmosphere | Moderate immersion, understated and customizable |
| Accomplishment capture | Optional, contextual prompts rather than mandatory post-session journaling |
| Distraction management | Flexible, user-controlled blocking only if feasible without delaying the core |
| Privacy/account | Local-first; no mandatory account |
| Artificial intelligence | Deferred until core value is established |
| Monetization | Deferred pending validation |

## 3. Problem, audience, and positioning

### 3.1 Problems to solve

1. People often know they should work but struggle to begin when tasks are ambiguous, intimidating, or scattered across tools.
2. Focus timers can record effort without helping users connect that effort with desired outcomes.
3. Planning systems can encourage overcommitment, excessive organization, and busywork rather than meaningful results.
4. Disruptions and legitimate interruptions make rigid focus routines difficult to sustain.
5. Progress toward long-term ambitions is difficult to perceive, especially when work requires many incremental steps.
6. Productivity applications can create guilt through broken streaks, rigid routines, judgmental scoring, and pressure to work longer.
7. Users may need to coordinate timers, task managers, habit trackers, journals, and analytics without a coherent workflow.

These are discovery hypotheses, not findings from completed user interviews.

### 3.2 Target audience

The long-term target is general productivity enthusiasts who value self-improvement, meaningful achievement, flexible structure, and thoughtfully designed software.

For initial research, prioritize a psychographic segment rather than attempting to serve everyone: people who undertake self-directed work, learning, projects, or ambitions; regularly decide what to work on next; and want to develop consistent execution without rigid productivity rules. Representative participants may include software engineers, knowledge workers, independent creators, students, and lifelong learners.

Illustrative jobs to be done:

- **When I know a task is important but feel resistance**, help me identify and start a manageable next action.
- **When I am working on something difficult**, help me protect attention, handle interruptions, and return to my intention.
- **When I plan my day**, help me choose a realistic workload rather than overcommit.
- **When I pursue a long-term goal**, help me see how today's work contributes to real milestones.
- **When I finish working**, help me recognize what mattered and leave a clear continuation point.
- **When I return after a difficult or inactive period**, help me begin again without shame or lost rewards.

### 3.3 Positioning and differentiation

The application should be useful enough to replace an ordinary focus timer while providing a richer standalone planning and personal-growth experience. Its differentiation is a coherent connection between planning, execution, outcomes, and personal history — not a checklist of features or an attempt to recreate an existing product.

Prior discovery reviewed examples of minimalist focus timers, distraction blocking, time analytics, daily planning and shutdown rituals, atmospheric sound, and gamified focus experiences. These demonstrate substantial feature overlap in the market; uniqueness of the combined experience remains a hypothesis to test. References are listed in Appendix A.

## 4. Product goals and non-goals

### 4.1 Goals

- Help users start intentional work with minimal friction.
- Offer adaptable focus, interruption handling, and restorative breaks without rigidly enforcing a single method.
- Support realistic daily priorities and capacity.
- Make meaningful progress toward personal ambitions visible without equating elapsed time with achievement.
- Create a pleasant, premium, emotionally rewarding experience that remains useful when decorative elements are disabled.
- Preserve accomplishments and lessons as a personally valuable long-term record.
- Respect autonomy, accessibility, privacy, rest, and sustainable working rhythms.

### 4.2 Explicit non-goals for the initial product

- Replacing comprehensive team project management, document editing, note-taking, calendars, or collaboration systems.
- Social feeds, competitive leaderboards, productivity rankings, multiplayer games, virtual currencies, loot boxes, or punitive streaks.
- A complex simulation, virtual pet care system, RPG economy, or elaborate virtual world.
- Universal productivity or personal-worth scores; rewarding longer working hours irrespective of results.
- Mandatory life planning, task estimation, habits, journaling, or onboarding questionnaires.
- Always-on AI coaching, automatic surveillance, or opaque activity classifications.
- Mandatory cloud account, synchronization infrastructure, or cross-platform clients.
- Final pricing, monetization mechanisms, brand identity, or implementation architecture.

## 5. Product principles and hierarchy

| Pillar | Design implication |
| --- | --- |
| Direction | Make today's priorities and personal ambitions understandable. |
| Execution | Starting and resuming work should be easier than organizing it. |
| Progress | Reward self-defined meaningful milestones, not manufactured points or elapsed focus minutes. |
| Reflection | Preserve useful evidence; offer optional interpretation rather than judgment. |
| Sustainability | Rest, changed plans, skipped habits, and inactivity are normal and must not be punished. |

Autonomy, competence, and a supportive sense of connection inform the experience. Users choose their goals, session methods, amount of structure, and level of atmosphere. Accomplishment feedback acknowledges their own goals rather than manufacturing pressure. Design for emotional value and reliable utility, not time spent inside the application.

## 6. Experience model and functional areas

### 6.1 Core experience loop

1. Choose direction: establish an intention, activity, or journey milestone, or start freely.
2. Plan realistically: choose daily priorities and optional capacity/time estimates.
3. Enter focus: select a method, reduce distractions, and work.
4. Recognize an outcome: record progress, learning, a discovery, an unresolved issue, or completion when useful.
5. Connect progress: associate relevant outcomes with journeys and milestones.
6. Reflect and recover: view accomplishments, rest, leave a continuation note, or finish for the day.

Any step may be skipped when it is unnecessary. The core focus path must work without an account, goal, task, habit, time estimate, or reflection.

### 6.2 Conceptual information architecture

| Area | Responsibility | Primary action |
| --- | --- | --- |
| Today | Daily intention, planned activities, capacity, quick start, daily highlights | Start or resume meaningful work |
| Activities | Tasks, habits, inbox, lightweight organization | Create, capture, prioritize, or select an action |
| Focus | Persistent focus state, timer/session controls, breaks, interruption capture, contextual outcome | Begin, sustain, recover, or conclude a session |
| Atlas | Personal journeys, milestones, visual trails and relevant activities | Choose direction or recognize meaningful progress |
| Journal | Factual session history, accomplishments, milestones, reflections, insights | Review or record progress and learning |
| Personalization | Focus preferences, appearance, sound, motion, notification choices, privacy/data settings | Adapt the experience to the individual |

Focus is a cross-cutting experience accessible from Today, an activity, a journey, and the native menu bar; it need not be a separate top-level navigation destination. Names, navigation placement, interaction details, and visual identity are provisional.

### 6.3 Conceptual relationships (product semantics, not a storage design)

- A journey is a personal ambition, finite or open-ended, with optional milestones.
- A milestone is a meaningful result or intermediate destination, not simply a large task.
- A task is an actionable commitment; a habit is a repeated behavior. Either can support a journey independently or be unrelated to any journey.
- An inbox item is an unprocessed thought, idea, distraction, or commitment that can later become an action, a relevant note, or be dismissed.
- A focus session can relate to a task, milestone, journey, habit, or no associated entity.
- A session is evidence of effort; an outcome is the user's account of what changed. An outcome may span several sessions, and an accomplishment can occur without a recorded session.
- A relevant outcome may be linked to a milestone without automatically marking it complete.
- The Journal preserves history and meaningful outcomes; the Atlas reflects journey state. Users should not need to enter the same accomplishment in multiple places.
- Plans and journey paths may be revised without erasing the factual record of prior activity. Associations and historical corrections must be understandable.

## 7. Initial-release scope and requirements

Priority definitions: **P0** proposed complete core release; **P1** desired enhancement, deferrable; **C** conditional; **Later** not part of the initial commitment. The acceptance criteria below define observable product behavior, not technical implementation.

### 7.1 Today and onboarding

| ID | Priority | Requirement / user value | Acceptance criteria |
| --- | --- | --- | --- |
| TD-01 | P0 | Today is the default daily experience, surfacing a useful next action. | User can see daily priorities, planned activities, quick start, and current session state without configuring a journey. A fresh day does not imply unfinished work is failed. |
| TD-02 | P0 | Optional daily primary intention and secondary priorities. | User can add, edit, remove, defer, or change today's direction; a standalone focus session remains accessible. |
| TD-03 | P0 | Optional time estimates and personal daily capacity. | User can set a time budget and estimate selected activities; planned time and remaining/over-capacity status reflect known estimates. Unestimated work is disclosed rather than treated as zero effort. No task requires an estimate. |
| TD-04 | P0 | Practical day planning and replanning. | User can schedule or defer tasks, reorder priorities, mark outcomes, and revise the day after an interruption. Incomplete work is not auto-marked complete or treated as punishment. |
| TD-05 | P0 | Lightweight onboarding. | A new user can start a focus session immediately with sensible defaults; account creation, setup, journey creation, and personal questions are optional or absent. |
| TD-06 | P1 | Optional daily opening/closure ritual and highlights. | User can review accomplishments, leave a continuation note, and end the day or skip the ritual without losing progress. |

Capacity design: expose that planned activity duration is an estimate, not a prediction or guarantee. Leave space for breaks and unexpected work; do not use a full schedule as a success criterion. Calendar-based time blocking is not required for the initial planning experience.

### 7.2 Focus and recovery

| ID | Priority | Requirement / user value | Acceptance criteria |
| --- | --- | --- | --- |
| FO-01 | P0 | Flexible session modes: Pomodoro, Deep Work, Momentum, and open-ended Flow. | User can choose a mode, customize supported durations, and begin with no associated activity. Suggested presets are configurable; 25/60/5 minutes are illustrative examples, not universal recommendations. |
| FO-02 | P0 | Intentional sessions and clear next actions. | User can optionally select an activity or enter an intention, start quickly, and change or remove that association without invalidating prior actual work. |
| FO-03 | P0 | Session lifecycle and interruptions. | User can start, pause, resume, finish early, extend a timed session, or continue beyond a completed interval. Active focus, paused time, and break time are distinguishable. Stopping early is not automatically recorded as failure. |
| FO-04 | P0 | Restorative breaks and user control. | User may take, prolong, skip, or end a break; can finish the workday rather than begin another session. Breaks do not generate negative feedback. |
| FO-05 | P0 | Quick interruption capture. | User can capture a thought or interruption during a session without leaving the focus experience; the item is available in the inbox afterward, and the original intention remains accessible. |
| FO-06 | P0 | Continuation thread. | User can leave or edit a short next-action/resumption note; later, they can resume the relevant work directly or choose another action. |
| FO-07 | P0 | Contextual end-of-session outcome. | User may record completion, partial progress, learning, a discovery, or next action, or dismiss the prompt; recording duration alone does not imply task or milestone completion. |
| FO-08 | P0 | Trustworthy persistent session behavior. | Changing windows or closing the main window does not silently reset an active session. On reopen or recovery, the user sees an understandable state and can resolve ambiguity; duplicate sessions or unearned focus time are not silently added. Sleep, clock changes, force-quit, and abnormal shutdown are scenarios requiring explicit behavior validation. |
| FO-09 | P0 | Unobtrusive during focus. | Essential controls and current intention remain available; rewards/reviews and unrelated prompts do not interrupt concentration. |
| FO-10 | P1 | Configurable focus atmosphere and optional compact floating view. | User can enable a simple ambient mode or compact view, disable motion and sound, and keep the experience useful with all atmosphere turned off. |

A proposed product behavior to resolve before implementation: system sleep or ambiguous downtime must not automatically count as confirmed focused work. Restore a clear state and allow correction. Evaluate how timed countdowns should behave during sleep without compromising accuracy or autonomy.

### 7.3 Activities: tasks, inbox, habits

| ID | Priority | Requirement / user value | Acceptance criteria |
| --- | --- | --- | --- |
| AC-01 | P0 | Lightweight actionable task management. | User can create, edit, complete, reopen, archive/delete, and organize tasks with optional priority, dates, time estimates, and simple subtasks. Comprehensive dependencies, custom fields and nested project systems are out of scope. |
| AC-02 | P0 | Flexible task relationships. | User may associate a task with a journey/milestone, plan it for today, or leave it standalone. A completed focus interval does not automatically complete a task. |
| AC-03 | P0 | Universal inbox. | Capture works independently of a focus session; user can later convert an inbox item into a task, associate it with appropriate journey/context, preserve it as a note where supported, or dismiss it. |
| AC-04 | P0 | Supporting habits. | User can define a simple recurring behavior, mark or correct a completion independently of a focus timer, pause it, and optionally link it to a journey. Missed days do not erase history. |
| AC-05 | P1 | Flexible consistency views. | User can inspect completed versus planned occurrences over an appropriate time period, including planned rest/non-habit days, without a punitive daily streak or pressure to increase the target. |

Complex recurrence rules, comprehensive habit coaching, and mandatory streak mechanics are deferred. Basic habit scheduling granularity is a remaining scope decision; prioritize simple daily or selected-day routines.

### 7.4 Atlas: journeys and milestone progression

| ID | Priority | Requirement / user value | Acceptance criteria |
| --- | --- | --- | --- |
| AT-01 | P0 | Multiple independent journeys. | User can create finite or open-ended journeys, choose their own purpose, and maintain multiple active or paused journeys. Users can work without belonging to a journey. |
| AT-02 | P0 | Meaningful milestones. | User can create, edit, reorder, and mark milestones complete or reopen them. A milestone is user-confirmed; hours spent and timer completions alone never complete it. |
| AT-03 | P0 | Visual trail representing genuine progression. | User can distinguish previous, current, and future milestones, where applicable, and identify what advanced. Open-ended journeys do not require a fake percent or final destination. A journey's path can change. |
| AT-04 | P0 | Connected activities and accomplishments. | User can view relevant tasks, habits, session/outcome evidence, and accomplishments in a journey; one recorded outcome can be reflected in its relevant contexts without duplicate manual entry or double-counted reporting. |
| AT-05 | P0 | Pause, complete, archive, or change direction. | User can pause a journey or conclude that it is no longer suitable; historical accomplishments are not erased as a penalty. Deletion is explicit and has understandable consequences. |
| AT-06 | P1 | Meaningful milestone/finished-journey keepsakes. | A milestone or completed journey may receive an elegant, dismissible visual acknowledgment linked to that achievement rather than currencies, random rewards, or accumulated minutes. |

Progression model: effort (duration), actions performed, self-reported outcomes, learning, and completed milestones are distinct. A milestone trail advances through real, user-defined confirmation. Partial progress and revised goals are valid. For a finite journey with well-defined milestones, a factual count may be displayed, but a count should not be presented as an objective measure of life progress.

### 7.5 Journal and insights

| ID | Priority | Requirement / user value | Acceptance criteria |
| --- | --- | --- | --- |
| JR-01 | P0 | Factual session and activity history. | User can inspect recorded sessions and activity completions with relevant context, accurately distinguishing effort from outcomes. History remains available without mandatory daily writing. |
| JR-02 | P0 | Personal accomplishments. | User can create, edit, or remove a meaningful accomplishment, including one achieved outside the application; may link it to an activity, journey, or milestone; it appears in the Journal and relevant Atlas context without duplicate entry. |
| JR-03 | P0 | Preserve lessons and continuation notes. | User may capture a discovery, learning, partial outcome or useful thought without declaring a completed task; can return to the relevant context later. |
| JR-04 | P1 | Optional daily and weekly reflection. | User can review highlights and unresolved items, record personal observations, and skip the review; no guilt-based messaging after a low-output or inactive day. |
| JR-05 | P1 | Basic descriptive insights. | User can review actual focus durations, interruptions as recorded, journey/task context, habit consistency, and meaningful outcomes for appropriate periods. The views explain relevant data limitations, distinguish estimates/self-reports from factual records, and do not create a universal productivity score. |
| JR-06 | P1 | Long-term retrospective foundation. | User can revisit accomplishments and milestones over time; richer monthly/annual visual retrospectives are future enhancements, not required for release. |

Personal insights should be descriptive, context-aware, and actionable. Do not infer value from application switches, guarantee improvements from correlations, or portray a score as evidence of a person's capability. Any later recommendations must acknowledge limited samples and user context.

### 7.6 Native macOS and distraction management

| ID | Priority | Requirement / user value | Acceptance criteria |
| --- | --- | --- | --- |
| MX-01 | P0 | Native macOS menu bar companion. | User can see current focus state and start, pause/resume, or conclude a session without opening the main window. |
| MX-02 | P0 | Fast keyboard-first workflow. | Common actions, including start/resume and quick capture, are reachable without hunting through navigation. Global shortcuts are configurable/feasibility-checked against system constraints. |
| MX-03 | P0 | Reliable, consent-aware notifications. | User can choose relevant focus/break notifications, disable them, and use the application when permission is denied. Notifications must not become engagement spam. |
| MX-04 | P1 | Optional floating focus interface, appearance integration, and multi-display behavior. | User can keep intention/time/controls visible when desired, dismiss the view, and use multiple application windows without duplicate or contradictory active-session state. |
| MX-05 | C | Optional app/website blocking. | Users explicitly choose categories or items, can inspect what is restricted, choose an appropriate override, and disable blocking. Failures, missing permission, or unsupported environments leave ordinary focus and recovery available; no restrictions remain unintentionally after a session. |
| MX-06 | Later/C | Desktop widgets, system Focus adaptations, Apple Shortcuts, Calendar and Reminders integrations. | Each requires platform/version, permissions, usefulness, and distribution review. These capabilities must not become dependencies for the standalone initial experience. |

Blocking release gate: investigate supported APIs, permissions, privacy impact, user control, distribution constraints (including a possible Mac App Store distribution), reliability, and release/testing impact. Conditional inclusion is approved only if feasible without delaying the core. Avoid quiet tracking of website history or detailed app activity as a requirement for the initial version. The exact capabilities, distribution route, and system-wide shortcut feasibility are not predetermined.

### 7.7 Atmosphere, accessibility, and subtle gamification

| ID | Priority | Requirement / user value | Acceptance criteria |
| --- | --- | --- | --- |
| EX-01 | P0 | Premium, understated completion and transitions. | Feedback is brief, understandable, dismissible, and does not interrupt ongoing work. Quick start does not require a recurring animation. |
| EX-02 | P1 | Abstract companion. | A symbolic presence may subtly reflect idle, focus, break, or accomplishment state; it can be hidden and never suffers, decays, or shames the user absent from the app. |
| EX-03 | P1 | Small curated environment and sound collection. | User chooses a focus atmosphere, sound, or silence and can disable decorative effects entirely. Media and imagery must be original, licensed, or otherwise authorized; no copied proprietary worlds or characters. |
| EX-04 | P0 | Accessible and configurable experience. | Essential functions are usable without animation, color alone, or audio; support keyboard navigation, system appearance/reduced-motion preferences, legible text, and meaningful accessibility labels. Relevant assistive-technology behavior is tested before release. |
| EX-05 | P0 | Non-manipulative reward philosophy. | Users experience actual accomplishments and personal milestones, not power/experience levels, random reward mechanics, public leaderboards, penalty streaks, reward currencies, or prompts to work longer to unlock content. |

No final look, companion shape, environmental aesthetic, iconography, or UI layout has been chosen. Discovery metaphors such as an Atlas, light, compass, and book of accomplishments are conceptual, not design assets.

## 8. Representative user journeys and exceptional cases

| Scenario | Expected experience and outcome |
| --- | --- |
| First launch | User opens Today and can immediately start a session, without account or goal setup. Afterward, optional guidance demonstrates the broader experience at a relevant moment. |
| Ordinary day | User selects an intention, chooses a manageable number of activities, optionally estimates workload, enters focus from Today, revises the plan if necessary, and optionally closes the day. |
| Long-term ambition | User creates a journey and milestone, identifies next actions, starts focus, captures actual progress, and later confirms a meaningful milestone; both trail and Journal reflect the same accomplishment. |
| Standalone or offline activity | User completes a chore, habit, or meaningful real-world activity without timing it or inventing a journey; can record an accomplishment independently. |
| Legitimate interruption | User captures or handles an interruption, pauses or ends the session when necessary, and returns to the previous intention without a failure state. |
| Timer finishes while in flow | User chooses finish, extension, open-ended continuation, or a break; no forced disruption or duplicate counting. |
| Difficult day / returning after time away | Prior accomplishments remain visible, unfinished work can be revised, paused journeys stay paused, and the app welcomes the user without punitive streaks or a neglected companion. |
| Goal changes | User adjusts or pauses a journey or archives an abandoned direction while preserving relevant learning and history where desired. |
| Permission or blocker failure | User receives understandable, non-alarming feedback and retains access to core focus, planning, and history without blocking privileges. |
| Session state ambiguity | User sees a coherent restored session or can reconcile it; uncertain duration is not silently presented as confirmed effort. |

## 9. Product quality and trust requirements (proposed)

| ID | Priority | Quality requirement / acceptance expectation |
| --- | --- | --- |
| QT-01 | P0 | The product is local-first and useful without internet or a mandatory account. Core actions, session timing, personal organization, and history remain usable offline. No mandatory remote AI, sync, or external integrations. |
| QT-02 | P0 | Personal ambitions, task descriptions, journal records, focus history, and activity data receive privacy-conscious handling. No default background upload, sale, or detailed third-party surveillance of personally sensitive contents. Any future remote processing requires explicit review, transparent disclosure, and consent where appropriate. |
| QT-03 | P0 | User data can be created, edited, corrected, archived and explicitly deleted where appropriate; deletion consequences are clear and restore/backup limitations are communicated. Propose a practical export/data-portability path before release; exact formats and backup/restore scope remain open. |
| QT-04 | P0 | Timing and status are trustworthy across main-window/menu bar use and common interruption or recovery cases. User corrections are reflected in descriptive history and aggregates; no phantom focus time or duplicate records. |
| QT-05 | P0 | Core interactions remain responsive and low-friction on the supported Macs; focus must not noticeably interfere with the work being performed. Define measurable performance and resource budgets after identifying supported macOS versions/devices. |
| QT-06 | P0 | The app communicates permissions only when relevant, provides useful fallbacks, and does not force unrelated permissions to start a timer or plan a day. Blocking overrides and release behavior are deliberate and reversible if that capability ships. |
| QT-07 | P0 | The experience supports rest, autonomy and users with varying routines; disable optional prompts/rewards/ambient modes and do not penalize inactivity, changes of plan, or fewer hours of work. |
| QT-08 | P0 | Accessibility is part of release acceptance, not a future cosmetic enhancement; test controls, status changes, keyboard-only interactions, reduced motion, contrast, and non-audio feedback. |

Security design, local persistence architecture, backup handling, distribution, data retention defaults, and platform-specific performance/availability requirements require separate specification and feasibility review. No stack is selected by this PRD.

## 10. Initial product acceptance gate

The proposed balanced release should satisfy the following product checks before it is considered complete:

1. **Independent utility:** A first-time user can begin, manage, and finish a focus session without setup, account, journey, or connection to another service.
2. **Daily planning:** A user can define a realistic daily plan with optional estimates, understand over-capacity and unestimated work, select a next action, and revise plans easily.
3. **Meaningful vertical slice:** Create a journey and milestone → plan an activity → focus → record an outcome → confirm a milestone if appropriate → see relevant Atlas and Journal history, without repetitive data entry.
4. **Flexibility:** Standalone tasks, habits, freely started sessions, partial outcomes, changed goals, interruptions, and rest are legitimate paths.
5. **Native experience:** Main application and menu bar provide consistent session state. Denied optional permissions do not prevent core use.
6. **Outcome integrity:** Focus minutes, actions, outcomes and milestone completion remain distinct; no universal score, automatic milestone advancement based on minutes, or fabricated completion when interrupted.
7. **Privacy and reliability:** Core experience operates offline, data remains under user control, and ambiguity/corrections do not silently distort personal records.
8. **Experience quality:** The focus experience is mature, unobtrusive, accessible, visually coherent, and still useful when optional atmosphere/gamification is disabled.
9. **Conditional feature isolation:** Unavailable or deferred blocking, integrations, AI, synchronization, or advanced visual content do not leave the core experience incomplete.

P1 capabilities improve the balanced release but should not displace P0 quality. Conditional work only enters the release scope after a separate product/feasibility decision.

## 11. Success measures and validation plan

### 11.1 Proposed product signals

Potential north-star hypothesis: **meaningful progress days**, days on which a user recognizes that something important moved forward. This is an internal discovery signal, not a compulsory daily target, score, or proof of productivity. Unrecorded days and rest are not failures.

| Signal | What it helps evaluate | Qualification |
| --- | --- | --- |
| Time and friction to begin focus | Whether the app removes barriers to starting | Observe both quick-start and planned paths |
| Successful continuation after disruptions | Whether focus recovery is genuinely useful | Legitimate interruptions are not automatically bad |
| Meaningful outcomes recorded | Whether users find accomplishment capture useful | Self-reported and optional; fewer entries need not mean less progress |
| Journey creation and milestone use | Whether the Atlas adds value | Voluntary use, not forced onboarding |
| Qualitative comparison with current tools | Why people would choose the product | Different user groups may value different outcomes |
| Self-reported clarity and satisfaction | Whether the product feels supportive and useful | Avoid claims of objective well-being improvement based on this alone |
| Voluntary return over time | Whether utility persists after novelty | Rest and appropriate non-use are healthy |
| Privacy, accessibility, recovery confidence | Whether the product earns user trust | Include denied permissions, accessibility settings, and interrupted sessions |

No numeric adoption, retention, clinical/health, revenue, or working-time improvement targets have been established. Baselines and practical thresholds should be chosen after research. Local descriptive analytics and consent-based usability research are compatible with a local-first product; central telemetry is not assumed or authorized by this PRD.

### 11.2 Validation approach (pre-development and subsequent test planning)

- Interview a small, varied initial group of self-directed knowledge workers, creators, students, and learners. Ask them to demonstrate existing planning, focus and reflection behavior rather than only react to an attractive concept.
- Conduct concept walkthroughs contrasting a conventional timer/task workflow with Today → Focus → Atlas/Journal. Test perceived usefulness and switching reasons.
- Compare lightweight versus more guided planning and outcome capture; identify moments of friction or unwanted pressure.
- Test whether the journey trail and journal have personal meaning without animation or reward systems; examine finite and open-ended goals.
- Investigate blocker/distribution/permission feasibility with a targeted platform review, without committing the release to a specific approach.
- Review concise scope alternatives with the product owner before approving development.
- After later authorization to build, use representative scenario-based usability, accessibility, privacy and session reliability checks as release gates.

The strongest validation question is: **What does this product help people achieve that they struggle to accomplish with their existing tools?** Aesthetic praise alone is not evidence of adoption.

## 12. Unvalidated assumptions and risk register

| ID | Unvalidated assumption or risk | Consequence | Proposed validation / mitigation |
| --- | --- | --- | --- |
| R-01 | Integrated planning and focus are preferable to specialized tools. | Users retain existing tools and use only the timer. | Observe current workflows; require a clear reason to switch. |
| R-02 | Users want personal journeys and milestone trails. | Atlas becomes unused administration. | Keep it optional and simple; compare real examples with conventional goal lists. |
| R-03 | Contextual outcome capture adds lasting value. | Reflecting becomes an interruption or obligation. | Test skip, quick capture, and later edit paths; distinguish factual logs from chosen accomplishments. |
| R-04 | Capacity and time estimates improve realism. | Estimating becomes busywork or creates false confidence. | Optional estimates; disclose unknowns; evaluate actual user behavior. |
| R-05 | An abstract companion or atmosphere deepens attachment. | Decorative novelty consumes resource or distracts. | Make it optional and low-complexity; test utility without it. |
| R-06 | Broad audience shares a coherent core workflow. | Feature bloat from conflicting needs. | Recruit a narrower initial psychographic segment; prioritize repeated problems. |
| R-07 | Subtle emotional differentiation creates sustained preference. | Users lose interest after novelty. | Validate core focus utility independently; investigate return reasons over time. |
| R-08 | Realistic outcome-based trails work for diverse goals. | False progress metrics or difficult milestone modeling. | Support finite and open-ended journeys, editing, partial progress and manual confirmation. |
| R-09 | The balanced scope is manageable while preserving polish. | Large surface area lowers quality and delays validation. | Protect P0 vertical slice; defer P1/conditional complexity; perform effort review later. |
| R-10 | Flexible blocking is safe and distributable. | Permission barriers, failures, privacy concerns or release delays. | Separate feasibility gate and user-control safeguards; omit if unsuitable. |
| R-11 | Local-first standalone operation meets users' continuity needs. | Users expect cross-device sync, backup or external task integration. | Explore those expectations; provide clear initial constraints and investigate portability. |
| R-12 | Commercial demand exists for a premium companion. | Adoption or willingness to pay is insufficient. | Validate target problem and alternatives first; pricing, willingness-to-pay research and packaging remain open. |

## 13. Future expansion (direction, not committed roadmap)

| Horizon | Opportunity | Decision gate |
| --- | --- | --- |
| Richer personal journeys | Deeper Atlas experiences, milestone keepsakes, richer retrospectives, supportive habit insights | Evidence that initial Atlas/Journal are used and meaningful |
| Adaptive productivity | Personal observations, tailored session recommendations, workload suggestions, guided planning | Useful patterns with adequate context; privacy and reliability review |
| Connected workflows | Calendar, Reminders, Shortcuts, optional external task tools, widgets, backup and cross-device continuity | User demand, platform feasibility, explicit account/data choices |
| Intelligent assistance | Optional goal decomposition, summarization and adaptive guidance; AI remains deferred for the initial experience | Demonstrated problems requiring intelligence, cautious privacy and accuracy evaluation |
| Personal development companion | Learning journeys, skill development, guided goal exploration, optional shared or supportive experiences | Core users request expansion; avoid social pressure or distraction |

Future monetization, packaging, account/sync strategy, additional platforms, team/social experiences, content expansions, and AI features require separate proposals and approvals.

## 14. Deferred and open decisions

| Decision | Current position / owner review needed |
| --- | --- |
| Product name, branding, final visual identity | Trailmark is the confirmed app name. Final visual identity remains open. |
| Platform support range, distribution route, system permissions | Native macOS confirmed; supported releases, Mac App Store vs. alternative distribution, and permission strategy open. |
| Technology stack, architecture, persistence, implementation sequencing | Intentionally not selected. The product semantics and quality requirements guide a later, separate design phase. |
| Session/recovery timing details | Explicitly define sleep, quit, restart, clock changes and correction behavior before implementation; keep user-facing integrity principle. |
| Navigation and detailed UX/UI interactions | Today-first and core areas confirmed; final labels, layout, visual motion, onboarding and detailed flows open. |
| Data portability, backup and restore | Local-first confirmed; minimum export, exact formats, restore depth, retention and future migration/sync behavior need review. |
| Distraction blocker | Conditional feasibility gate; scope, permission behavior, override ergonomics and distribution unresolved. |
| Habit schedule granularity and refinements | Supporting habits confirmed; keep initial recurrence simple; advanced patterns deferred. |
| Atmosphere and content production | Subtle confirmed; exact environment count, companion form, audio, asset provenance and resource budget open. |
| Analytics thresholds, baseline and insight methods | Meaningful outcomes over raw hours confirmed; thresholds and aggregate interpretation need validation. |
| User validation and release criteria details | Product direction approved; adoption, usability, differentiation, market fit and actual effort remain unvalidated. |
| Monetization and pricing | Deferred; no purchase/subscription model, currency, price or paywall selected. |
| AI and external intelligent services | Deferred; not needed for initial value. |

## 15. Next step and approval status

The discovery direction has been approved and consolidated. This draft is ready for product-owner review and refinement. It is not a finalized implementation specification or authorization to begin development.

Before committing an implementation roadmap, review P0/P1 scope, resolve material user-facing behavior and feasibility questions, complete concept validation appropriate to this stage, and approve a specific release boundary. Only then progress to UX exploration, architecture/technology selection, detailed design, and development as separately authorized.

## Appendix A — Discovery references

The following references were identified in the earlier competitive and macOS capability scan. They are examples of existing functionality, not a measured competitive ranking or proof of market demand. Platform behavior and distribution requirements should be re-verified when implementation decisions are made.

- [Flow: Focus & Pomodoro Timer](https://apps.apple.com/us/app/flow-focus-pomodoro-timer/id1423210932?platform=mac) — minimalist focus timer.
- [Session](https://www.stayinsession.com/learn/getting-started-with-session-pomodoro-app) — focus, intentions and workflow entry points.
- [Rize Productivity](https://rize.io/features/productivity) — focus, time tracking and insights.
- [RescueTime Focus Sessions](https://help.rescuetime.com/article/297-how-to-start-a-focus-session) — blocking and timed sessions.
- [Sunsama daily planning](https://www.sunsama.com/blog/the-official-daily-planning-guide) and [shutdown guide](https://help.sunsama.com/docs/usage-guides/daily-highlights/) — intentional planning and daily reflection.
- [Endel](https://apps.apple.com/us/app/endel-focus-sleep-sounds/id1346247457?platform=mac) — atmosphere and soundscapes.
- [Spirit City: Lofi Sessions](https://store.steampowered.com/app/2113850/Spirit/_City/_Lofi/_Sessions/) — gamified focus and virtual environments.
- [Self-Determination Theory: Basic Psychological Needs](https://selfdeterminationtheory.org/topics/application-basic-psychological-needs/) — autonomy, competence and relatedness; a motivation framework, not validation of the proposed product.
- [Apple menu bar extras](https://developer.apple.com/documentation/swiftui/menubarextra), [WidgetKit](https://developer.apple.com/documentation/widgetkit/), [App Intents](https://developer.apple.com/documentation/appintents/getting-started-with-the-app-intents-framework), [Focus](https://developer.apple.com/documentation/appintents/focus/), [EventKit permissions](https://developer.apple.com/documentation/EventKit/accessing-the-event-store) — examples of possible native integrations. No particular blocking implementation, permission, or App Store eligibility is assumed.
