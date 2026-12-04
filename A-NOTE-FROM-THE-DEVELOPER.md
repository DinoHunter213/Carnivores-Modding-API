# A note from the developer

This project started for a fairly simple and personal reason. I wanted to play the mobile version of Carnivores on my PC. Not the original PC games, but the mobile version I grew up with and spent countless hours playing as a kid. There was a certain sentimental value to getting it running natively on a computer.

That original goal was accomplished. Both Dinosaur Hunter and Ice Age are fully playable from start to finish, with every area, animal and weapon available as they were on mobile. No mods are required, nor were they ever intended to be.

It was only afterwards that I discovered the mobile modding scene and realised how limited the possibilities were for its modders. I thought I could contribute something worthwhile, so I kept going. What started as a personal project became a modding framework with a unified API across PC and Android, extensive documentation, and example mods for others to learn from and build upon.

I've been transparent about my use of AI from the very beginning. I could have easily chosen not to disclose it, but that wouldn't have felt right to me. Unfortunately, that transparency was not particularly well received.

Something I never felt the need to establish was my own technical background. I've been programming for years, with experience across more than ten programming languages and roughly a decade of experience in C++. AI considerably accelerated my development, but every architectural decision was mine, and every new bit of code I have manually went over. Nothing went out without being tested first. I never considered AI a substitute for understanding what I was building.

Much of my time in the community ended up being spent defending the project rather than discussing what could be done with it. To some extent, I understand why. An unfamiliar person appeared seemingly out of nowhere, presented a fairly substantial project in a short period of time, and openly acknowledged the involvement of AI. Given the community's previous experiences, scepticism is understandable. I just wish more of that scepticism had been accompanied by curiosity.

I had intended to stay considerably longer. There were features I wanted to implement, limitations I wanted to address, and people I had hoped to exchange ideas with. I was particularly looking forward to seeing what experienced modders could accomplish with the framework. Somewhere along the way, however, I lost much of the motivation I originally came with.

I don't regret making the project, nor do I regret sharing it. I simply don't find myself enjoying the involvement that came afterwards, which is why I've decided to wrap it up.

As far as I'm concerned, the project has served its purpose. The native PC port exists, the modding API works across PC and Android, and the examples provide a starting point for anyone interested in making their own mods. The documentation and example mods are MIT licensed: use them, modify them, build upon them. Everything will remain available.

The community mods site will keep running without me. Submissions are handled automatically by a bot that checks every upload before it is published: no programs or native code, none of the games' original files, every script has to parse, and every model, animation, texture and sound is checked against what the game can safely load. Script mods themselves run isolated with no access to your files or your system, and updates to a mod can only come from its original author.

I still believe it represents a considerable step forward for mobile modding, for where it currently stands at the very least, regardless of whether I remain involved in its development.

To those who took the time to actually explore the framework, create something with it, ask questions, or provide feedback, thank you. Seeing people make use of something I had built was precisely what I had hoped for when I first decided to share it.

I hope someone finds a good use for what I've left behind.

Happy hunting, and happy modding.

- DinoHunter213
