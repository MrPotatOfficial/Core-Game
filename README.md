# Core-Game

This is a game I've been working on for fun, to try to demonstrate my coding capabilities. I've done my best to keep the codebase organized so that I can easily update and change stuff as needed, and I think I've done a pretty good job. This is the first major project that I've considered turning into a whole game.

Each script serves a purpose in the codebase, and I designed it so that it's easy to navigate despite the various ModuleScripts working with one another.

---

1. CoreState

The `CoreState` ModuleScript handles pretty much all of the cores operational state information. It tracks the cores status, maintains it, and controls core events occuring. It also ensures that the different core events don't happen at the same time, as well as send announcements based on the core status.

---

2. Incidents

The `Scheduler` ModuleScript handles the different gameplay incidents that can occur, different from core events. Each incident affects the core in some way, which can be seen by looking through the ModuleScripts in the `Incidents` folder. It's designed so that each incident just has to have a ModuleScript with functionality inside of the folder, and the `Scheduler` module will handle executing it randomly. It's also designed to allow multiple events to occur at the same time, while preventing multiple of the same events from happening.

---

3. Announcements & Notifications

The `Announcements` module handles all announcements and notifications to the player, using a simple API. It handles the connections between events and the API calls, and can even distinguish between notification types when `sendNotice` is called.

---

Each system is required in order to work the game. Without one, core aspects wouldn't function properly. I've done my best to explain what each does, despite the fact that I struggle to explain things. If you look through the code, you'll see how each system interacts with each other, allowing the game to function properly.
