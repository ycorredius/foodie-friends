# Things to review

Decisions we made with open questions attached. Each entry records what we decided, why, and the ideas we want to come back to. Revisit them before building the feature named under "Revisit when".

## Editing planned meals in shared households

**Decided:** 2026-11-01, during Phase 3 (meal planning).

**What we built**
- A meal slot can hold several recipes, so adding or moving a meal never replaces what's already there. The only bulk replace, copying a week onto one that has meals, requires `replace: true`.
- Each recipe can be planned only once per date and slot. Adding it again returns the existing meal, so double taps and retries don't create duplicates.
- Optimistic locking: editing a planned meal requires the `lock_version` the app last saw. If someone else changed the meal in the meantime, the edit is rejected with `409 Conflict` and the meal's current state, instead of overwriting their change. Deleting doesn't check the version.

Together these stop accidental overwrites. Every member of a household still has equal power, though: anyone can add, move, change or delete any meal, and the first save wins.

**Open ideas (nothing concrete yet, and not convinced either way)**
- **Roles in a household,** e.g. an owner and members. The owner's choices could override everyone else's.
- **Approval of changes:** members could propose changes to the plan that the owner has to accept before they take effect, rather than changing it directly.
- Or keep it as it is: equal members, conflicts caught by locking. That's simpler, and may be enough for most families.

**Questions to answer**
- Should members be able to edit the plan directly, or only propose changes? Does that differ between adding a meal and changing or removing someone else's?
- If changes need approval, where do pending proposals show up, and what happens if the owner never responds?
- Should deleting a meal also be protected by the version check, or by approval?
- How does this interact with the household manager role (e.g. private chefs managing several households, see the roadmap's Phase 10)? Is a manager an owner, or something else?

**Revisit when:** building Phase 10 (household sharing), before more than one person can edit a household's plan.

## Saved grocery lists when the plan changes

**Decided:** 2026-11-05, during Phase 4 (grocery lists).

**What we decided**
- Saved lists are **snapshots plus a nudge**: a saved list doesn't change when the plan does, so quantities never shift while someone is shopping. Instead the list will show a "plan changed" flag, and a regenerate action will update the generated items while keeping statuses and manual items. Saving and viewing lists are built; the flag and regenerate come in a later PR.
- Rejected: updating lists automatically (quantities could change mid-shop) and snapshots with no flag (lists could go out of date without anyone noticing).

**Open ideas**
- When regenerating, what happens to an item marked bought whose quantity went up? Keep it bought, or reset it to "to buy" for the difference?

**Revisit when:** building the plan-changed flag and regenerate.

## Food preferences: per person or per household

**Decided:** 2026-11-13, when the app was refocused on budgets and suggestions. Nothing is built yet; only the direction is set: suggestions respect diets, allergies, dislikes, cuisines and time available, and allergies are a strict filter on ingredient data.

**Open ideas**
- **Per household:** one set of preferences for the plan. Simple, and the plan is shared anyway, but someone has to merge everyone's needs by hand.
- **Per person, combined for the household:** each member sets their own; suggestions use the union of allergies and diets and avoid anyone's dislikes. More accurate for families, more to build, and it only matters once household sharing (Phase 10) exists.
- A middle path: store preferences per user now, and combine members' preferences when sharing arrives.

**Questions to answer**
- Are dislikes a hard filter (never suggest) or a soft one (suggest less often)?
- Should a member's diet (e.g. one vegetarian in the family) exclude meals for everyone, or suggest a variant for them?

**Revisit when:** building preferences in Phase 8.

## How accurate price estimates need to be

**Decided:** 2026-11-13. Costs start from seeded US national average prices, overridden by a household's own prices; store prices from grocer APIs come later.

**Open ideas**
- National averages can be well off in expensive or cheap areas. A regional adjustment (e.g. by state or ZIP code region, from public price indexes) could help before store prices exist.
- **Community prices** (Phase 9) are the longer-term answer: anonymous regional averages of what households paid. They need a minimum number of reporting households per ingredient and region before they're shown, both for privacy and so one odd price doesn't skew them. What that minimum is, how big a "region" is (state, metro area, ZIP prefix), and how to drop outliers (a typo of $40 for an onion) are still open.
- Estimates go stale: record each one's source and date, and decide how often to refresh them.
- Show how confident a cost is, e.g. "estimated" vs. "your prices", and "3 of 9 ingredients have no price".

**Questions to answer**
- Is a national average good enough for the first release, or is a regional adjustment needed to keep users' trust?
- Where should a household's own prices come from first: entered while checking off a grocery item, typed in on an ingredient, or both?

**Revisit when:** building price estimates in Phase 5.

## Meal prep

**Decided:** nothing yet. Raised 2026-11-13 as an idea to think through before it goes on the roadmap. Many people cook a batch of meals for the whole week on one day; it fits the budget mission well, because batch cooking and buying in bulk are among the biggest real savings and waste less food.

**Idea so far: separate when you eat from when you cook**
- Keep the plan as *what you eat when*: planned meals stay one recipe on a date and slot, with servings.
- Add a **prep session** on top: a day on which the household cooks batches that cover a set of planned meals (e.g. Sunday: burrito bowls ×5 for Mon–Fri lunch, chili ×4 for four dinners).
- Grocery lists, costs, budgets and suggestions all read the plan, so they'd keep working unchanged; plan templates and shared weeks would carry prep weeks too.

**What it could add**
- A **prep day view:** each recipe scaled to its full batch, and how to portion it ("5 containers: Mon–Fri lunch").
- A **prep week view** (the week's menu): the meals made for that week, with how many portions of each are left, which days and slots they're for, and links to their recipes. During the week it answers "what's in the fridge, and what's for lunch today?"; portions could be ticked off as they're eaten.
- A **gather ingredients screen** for prep day: everything to take out before cooking, each ingredient combined across all the session's recipes (e.g. "garlic: 9 cloves") with the split per recipe underneath, ticked off as it's set out. It's different from the grocery list: the grocery list is what to *buy* (whole packages, by store aisle), this is what to *use* (exact amounts, perhaps grouped by where it's kept: fridge, pantry, freezer). It reuses the grocery list's way of combining amounts, and could also be useful for cooking a single recipe, not just prep days.
- **How long food keeps:** fridge life and whether a recipe freezes well, as structured recipe data (not tags, since the app calculates and warns with them). Warn when a meal would be eaten after its fridge life and suggest freezing those portions. Food safety guidance must come from a reliable source such as USDA.
- **Prep mode for suggestions:** fewer recipes that batch well and share ingredients, cooked on the chosen prep day(s).
- **Shared prep weeks** ("Sunday prep: 15 meals, $38, about 2½ hours") as shared weeks (Phase 6).

**Questions to answer**
- One prep day a week, or several (e.g. Sunday and Wednesday, so food stays fresh)? Which should the first design focus on?
- Do preppers mostly eat the same meal several days running, or prep **components** (a protein, a grain, roasted vegetables) and mix them into different meals? Components would need a different model than whole recipes.
- How strict should fridge-life handling be: a gentle note, or a clear warning that suggests freezing?
- Does prep time matter enough to estimate a session's total time, and can steps from different recipes be combined into one cooking order, or is that too complex?
- Should the prep week view track portions eaten (tick off "Monday's lunch"), or only show what was made? Tracking is more useful but asks the user to do something every day.
- Should the gather screen be grouped by recipe (cook one at a time) or by where ingredients are kept (one trip to the fridge, one to the pantry)? This needs a storage location on catalog ingredients, which doesn't exist yet.
- Where should it sit in the roadmap? One idea: a small phase right after costs (Phase 5), so suggestions (Phase 8) can include prep mode from the start.

**Revisit when:** the meal prep research is done, before planning Phase 8 (suggestions), since prep mode affects how suggestions are built.

## Ordering from grocery stores

**Decided:** 2026-11-13: after the MVP. The MVP must first prove that people care about costs and shared weeks. Nothing in the MVP blocks it: grocery list items already know their ingredient and combined amount, which is where matching would start.

**The idea:** send a grocery list to a store so the user can order it, either inside the app or by opening the store's site with the items in the cart. It completes the loop (plan, cost, list, order), brings real store prices into the app, and is a likely business model, since grocery partners often pay commission on orders.

**Possible routes** (check current terms; these programs change):
- **Instacart's developer platform:** send a list and open a page where the user picks a store and checks out. Covers many retailers at once.
- **Kroger's public API:** store prices, product search, and adding to a user's cart after they sign in to Kroger.
- **Walmart:** mostly through its affiliate program and add-to-cart links; deeper API access tends to be partner-only.

**The hard part is matching, not the integration:** turning "yellow onion, 1.5 lb" into a specific product and package size at a specific store, and handling items that are out of stock or have no good match. It's different for every store.

**Questions to answer**
- Which route first: one aggregator (Instacart) for reach, or one store (Kroger, Walmart) for real prices and deeper integration?
- How do users confirm or change matched products, and does the app remember their choices?
- **Mission conflict:** commission grows when users spend more, while the app promises they'll spend less. One rule could be to default to the cheapest suitable product and never steer users toward pricier ones. Is that enough, and should it be stated publicly?
- Does ordering replace the household's own prices, or feed them (the price at order time becomes "what you paid")?

**Revisit when:** the MVP has launched and shown that people use costs and shared weeks.

## Condensing the mobile app's tabs

**Decided:** 2026-11-13, while building the first tab shell. Keep the five tabs from [MOBILE_DESIGN.md](MOBILE_DESIGN.md) for now: Home, Explore, Plan, Groceries, Me.

**Why it came up:** Home ("This week") and Plan overlap. Both show this week: Home has the budget, savings and next meals, and Plan has the days and meals with a budget bar on top. A family planner could end up switching between two tabs for the same information. Home and Me don't overlap: Home is what's happening now (daily), Me is your household and settings (occasional).

**Options**
- **A. Merge Home and Plan** into one tab ("Week" or "This week"): budget and savings at the top, the days and meals below, the Innkeeper's picks when it's empty. Four tabs: Week, Explore, Groceries, Me. Removes the duplication; one fewer screen to build.
- **B. A, plus move Me to an avatar button** in the corner of the Week tab. Three tabs, each a daily job. Settings are one tap further away; Me may deserve its tab back once profiles and companions arrive after the MVP.
- **C. Keep five tabs** (the current choice).

**Questions to answer**
- Once Home and Plan exist as real screens, does switching between them feel like duplication?
- How often does a family planner open Me? If rarely, B.
- Shorter tab labels read better on Android ("Week" rather than "This week").

**Revisit when:** Home and Plan have real content (mobile milestones 3 and 5), so the overlap can be judged on real screens. Changing tabs later is a small change: one layout file and the tab table in [MOBILE_DESIGN.md](MOBILE_DESIGN.md).

## Subscriptions and pricing

**Decided:** 2026-11-23: after the MVP. Nothing is built and no prices are set. The app is already a hosted, multi-tenant service; charging a recurring subscription is what would make it a SaaS product. The MVP must first prove that people use costs and shared weeks, unless we decide to test willingness to pay before launch (that would redefine the MVP; see the questions below).

**Idea so far: one subscription per household**
- Charge the **household**, not each user: plans, templates and grocery lists already belong to it, so one subscription covers the whole family. That's also an advantage over single-user apps once household sharing (Phase 10) exists.
- **Free** builds the weekly habit: recipes, follows, a weekly plan, grocery lists, copying shared weeks.
- **Paid** is what saves money, so the price is easy to justify ("it pays for itself"): for example budget-based suggestions (Phase 8), a household's own prices and community prices (Phase 9), several members in a household (Phase 10), plan templates.
- A **trial** of the paid tier for new households, e.g. 14 days, started when the default household is created.
- When a subscription lapses, **keep the data and lock the paid features**, the same spirit as deactivation: nothing is lost if they come back.

**How it could be built**
- A `Subscription` on `Household`: status (`trialing`, `active`, `past_due`, `canceled`), plan, `current_period_end`, and the payment provider's ids.
- One entitlement check, e.g. `Household#entitled_to?(:budget_suggestions)`, used by controllers and views. The API answers with a clear error code the app can turn into an upgrade screen. This could be built early with every household entitled, so gating a feature later is a one-line change.
- **Payments** (check current terms; these change):
  - Mobile: Google Play and the App Store require their own billing for digital subscriptions, and take 15–30%. A service like **RevenueCat** wraps both and sends the backend one webhook.
  - Web (optional): **Stripe** Checkout and its billing portal, with lower fees.
  - The backend learns about payments only from signed **webhooks**; the app never decides on its own that someone has paid.
- Running a paid service also needs what Phase 7 already lists (hosting, email delivery), plus cloud photo storage, error tracking and backups, Terms of Service and a privacy policy, sales tax handling, and a business entity to receive payouts.

**Questions to answer**
- **Mission conflict:** the app promises to save money. Does putting the money-saving features behind a paywall feel fair, or should costs and budgets stay free and the paid tier add convenience (suggestions, templates, sharing)?
- Price: a typical consumer range is about $3–$10 a month. Monthly, yearly, or both? Is there a family or multi-household price (e.g. for the household managers in Phase 10)?
- Subscriptions, ordering commission (see "Ordering from grocery stores" above), or both? Commission has its own mission conflict.
- Mobile billing only at first (Android is the first release), or the web as well to avoid store fees?
- Should we test willingness to pay before or at the MVP launch, e.g. a "coming soon" paid tier, a waitlist or a pre-order? Doing that would redefine the MVP.

**Revisit when:** the MVP has launched and shown that people use costs and shared weeks, or earlier if we decide to test willingness to pay at launch.

## Several recipes in one meal slot (mains and sides)

**Decided:** 2026-11-16, while building "Add a meal" in the mobile app. Keep the rule from Phase 3: a meal slot can hold several recipes (each recipe once), so Tuesday dinner can be Sheet Pan Chicken plus Garlic Green Beans. When you pick a slot that already has meals, the add screen says so ("Tuesday dinner already has Black Bean Chili. This will be added alongside it.") before you confirm.

**Why it came up:** while testing, it looked wrong that a day could have "two dinners". Several recipes in one slot is right for a main plus a side or a dessert, but usually a mistake for two mains, and the app can't tell which. The notice makes it visible without blocking sides.

**Options considered**
- **A. Several per slot, with the notice** (chosen): no backend change, sides and desserts still work.
- **B. One recipe per slot, except snacks:** simple and strict, but rules out main plus side unless the side is folded into the main recipe.
- **C. A "side" concept:** each slot has one main, plus any number of sides or desserts attached to it. Clearer for the user ("Dinner: Sheet Pan Chicken, with Garlic Green Beans") and lets the app warn about a second main. Needs a role on `PlannedMeal` (main / side), probably using the recipe's `meal_type` (side, dessert) as the default, and changes to the add screen and the Plan day view.

**Open ideas**
- C looks like the better long-term answer; the user leans towards it.
- With C: should adding a second main replace the first, ask, or be allowed with a warning? Can a side exist without a main?
- Should grocery lists, costs and shared priced weeks treat sides differently (for example "cost per dinner" including its sides)?

**Revisit when:** after the MVP, or sooner if testers find "two dinners" confusing. Also before costs per meal (Phase 5), since a meal's cost may need to include its sides.

## Editing and deleting manual grocery items

**Decided:** 2026-11-23, after adding manual items to saved grocery lists ([#62](https://github.com/ycorredius/foodie-friends/pull/62)). Stop there: manual items can be added, and like any item they can be marked bought or have, but they can't be edited or deleted. Manual items are out of the MVP (see the MVP checks in [ROADMAP.md](ROADMAP.md)).

**Why:** manual items don't help a household see what its week costs, which is what the MVP is about, and building more around them felt like scope creep. Adding them was already built and small, so it stays.

**Design worked out, if we pick it up**
- `PATCH /api/v1/grocery_lists/:id/items/:item_id` lets manual items change name, quantity, unit and category; generated items still change only `status` and answer `422` ("can only be changed on manual items") for anything else, rather than ignoring it.
- Quantity and unit are replaced together: sending either replaces the amount, `quantity` alone is a plain count, `quantity: null` clears it.
- Renaming re-links the matching catalog ingredient (never creating one) but keeps the current category, since the household may have picked it.
- `DELETE` works for manual items only (`204`); generated items answer `422`, and are skipped by marking them `have`.

**Open ideas**
- Do manual items need a price at all? Items like paper towels have no catalog price, so checkout cost (Phase 5) would leave them out or need a household-entered price.
- Until edit and delete exist, a mistyped manual item can only be marked `have`. Is that enough?

**Revisit when:** testers ask to fix or remove a manual item, or when household prices (after the MVP) make manual items worth pricing.
