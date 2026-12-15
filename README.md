# REA i skyen

Dette repo sætter [REA (Reverse Engineer Anything)](https://github.com/morluto/rea)
op i Claude Code i skyen, så du kan bruge det fra Claude-appen på mobilen.

## Brug fra mobilen

1. Åbn Claude-appen, gå til **Code** og start en ny session på repoet
   `cwmunch/rea-parrent` i miljøet **rea-parrent**.
2. Læg den fil, du vil undersøge, i mappen `targets/`. Du kan committe den,
   uploade den i chatten eller bede Claude hente den fra en adresse, som
   miljøets netværk tillader.
3. Spørg fx: *"Brug REA til at forklare, hvad funktionen `main` i
   targets/program gør."*

## Hvad der er sat op

| Fil | Formål |
| --- | --- |
| `scripts/cloud-setup.sh` | Miljøets opstartsscript: JDK 25, Ghidra 12.2, JADX (jadx-headless-mcp 0.8.0), Apktool 3.0.3, `rea-agents` 7.1.0 og REA's skill. Alle downloads er checksum-kontrolleret. |
| `.mcp.json` | Registrerer REA som MCP-server med stierne til Ghidra, Java, JADX og Apktool. |
| `.claude/settings.json` | Godkender REA-serveren, så den starter uden spørgsmål. |

Scriptet i repoet er en kopi. Det, der faktisk kører, ligger i
cloud-miljøets indstillinger. Hvis du ændrer det ene, skal du også ændre det
andet.

## Begrænsninger

- Decompilere: Ghidra (programmer og biblioteker) og JADX (Android-apps). Hopper, IDA og Kuna er ikke installeret.
- Apps på selve telefonen kan ikke undersøges direkte. Filen (fx en APK) skal
  ind i sessionen.
- Funktioner, der kræver USB (adb) eller en skærm, virker ikke.
- Websites kan kun analyseres, hvis deres domæner er tilladt i miljøets netværk.
- Containeren slettes efter sessionen. Gem resultater ved at committe dem.

## Android-apps

Læg APK-filen i `targets/` og spørg fx: *"Brug REA til at undersøge
targets/app.apk: hvilke tilladelser beder den om, og hvordan logger den ind?"*
REA læser filen statisk og kører aldrig appen. Apps, der er delt op i flere
filer (split APK / XAPK / AAB), skal pakkes ud, så basis-APK'en kan vælges.

## Opdatering

Ret `REA_VERSION` (og eventuelt Ghidra-linjerne) i `scripts/cloud-setup.sh` og
i miljøets opstartsscript.
