# ChibiKaijuu
**A modern tamagotchi + idle + gacha game, built with Flutter/Flame.**  
**Um tamagotchi moderno + idle + gacha, feito em Flutter/Flame.**  

This README is a **complete, bilingual** specification for **ChibiKaijuu**. It covers gameplay, progression, gacha, the **Escape to the City** event, minigames, technical stack, architecture, assets, parameters, data model, testing, build/run steps, and roadmap.  
Este README é uma especificação **completa e bilíngue** do **ChibiKaijuu**. Cobre jogabilidade, progressão, gacha, o evento **Fuga para a Cidade**, minijogos, stack técnico, arquitetura, assets, parâmetros, modelo de dados, testes, passos de build/execução e roadmap.

---

# 🇬🇧 English Version

## 0) Table of Contents
1. Vision & Pillars  
2. Core Gameplay Loop  
3. Attributes, Mood & Idle/Offline  
4. Progression & Evolution  
5. Economy (Sources & Sinks)  
6. Gacha System (Odds, Pity, UX)  
7. **Escape to the City** (Full Logic)  
8. Minigames  
9. Tech Stack & Dependencies  
10. Architecture & Project Structure  
11. Assets & Art Direction (Sizes & Atlases)  
12. Config & Parameters (Tuning Table)  
13. Data Model & Persistence (MVP & Firebase-ready)  
14. Testing Strategy  
15. Build & Run (Flutter CLI & DreamFlow)  
16. Roadmap (MVP → Post-MVP)  
17. License & Credits  
18. FAQ

---

## 1) Vision & Pillars
**Fantasy:** raise a cute Kaijuu, keep it happy, evolve it, and collect goodies.  
**Pillars:**  
- **Care + Idle:** short sessions with meaningful offline gains.  
- **Clear Progression:** stages, upgrades, and missions.  
- **Collection:** gacha capsules, skins, mascots.  
- **Playful Risk:** if Mood drops, the Kaijuu may **escape** to the City (fun chaos mini‑game).

---

## 2) Core Gameplay Loop
1) **Care** for the Kaijuu (feed/play/bath/sleep) → get **Affection/XP**.  
2) **Collect idle** coins based on time and multipliers.  
3) **Spend** coins/affection on upgrades, consumables, and **gacha rolls**.  
4) **Open capsules:** cosmetics, boosters, fragments, mascots.  
5) **Evolve** to a new stage with visual changes and stronger passives.  
6) Repeat.

---

## 3) Attributes, Mood & Idle/Offline
**Bars:** Hunger, Fun, Hygiene, Energy (0–100).  
**Mood:** weighted average (Hunger 30%, Fun 30%, Hygiene 20%, Energy 20%).  
- High Mood (≥90) → up to **+20% idle bonus**.  
- Very low Mood (≤20 for sustained time) → **Escape event** can trigger.

**Decay (defaults):**  
- Hunger/Fun/Hygiene: **−8% per hour**.  
- Energy: **−4%/h** when awake; **+20%/h** when sleeping.

**Idle/Offline formula:**  
```
idle_gain = base_per_min * (1 + bonus_idle + bonus_mood + bonus_upgrades) * minutes_offline (capped)
```
- `base_per_min = 6` coins/min (default)  
- `bonus_mood` up to +0.20 when Mood is high  
- `offline cap = 480 min` (8h)

---

## 4) Progression & Evolution
**Stages:** Baby → Juvenile → Adult → Rare/Legendary (visual + passive bonuses).  
**Example requirements:**  
- → Juvenile: Level ≥ 5, Affection ≥ 80, **3x Common Fragments**  
- → Adult: Level ≥ 15, Affection ≥ 300, **2x Rare Fragments**  
- → Rare/Legendary: **Catalyst** from gacha + average Mood ≥ 80% for 3 days  
**Effect:** each stage boosts idle earnings (e.g., **+15% per stage**).

---

## 5) Economy (Sources & Sinks)
**Currencies/Items:** Coins (soft), Affection (social), Tickets, Fragments (Common/Rare/Epic/Legendary), Boosters, Cosmetics, Mascots.  

**Sources:**  
- Idle coins per minute (affected by Mood, upgrades).  
- Actions (feed/play/bath/sleep) grant small coins/affection/XP.  
- **Daily/Weekly missions** and **achievements** grant Tickets/Fragments.  
- Events (e.g., City success) grant extra rewards.

**Sinks:**  
- **Upgrades** (idle multipliers), **consumables**, **gacha rolls**, **cosmetics**.  

**Upgrade curve:** 10 levels, **+5%** per level, cost grows by **×1.25**.

---

## 6) Gacha System (Odds, Pity, UX)
**Rarities & odds:** Common 60%, Uncommon 25%, Rare 10%, Epic 4%, Legendary 1%.  
**Pity:** after **20 rolls** without Epic/Legendary, add **+0.5% Epic** and **+0.1% Legendary** per roll until hit.  
**Banners:** seasonal themes; featured items with slightly increased chance within their rarity.  
**UX:** insert “coin” → spin crank → capsule drops → suspense → reward screen (Equip/Use, Open another).

---

## 7) 🚨 Escape to the City (Full Logic)
**Trigger:** Mood ≤ 20 for **25s total** (with a **15s Irritated warning** window).  

**Flow:**  
1. **Mood Monitor** runs continuously.  
2. If Mood ≤ 20 for 15s → **Irritated** state (UI border pulse, short alert SFX).  
3. If still ≤ 20 for 25s (and not on cooldown) → **Escape** transition.  
4. Switch scene to **City parallax**; enable **CityEvent HUD**:  
   - **Confusion bar** (0–100), **Timer** (45–60s), Actions: **Calm**, **Play**, **Snack**, **Lullaby**.  
5. **Chaos grows:** `confusion += 12/min` (faster if Mood < 10 → +50%).  
6. **Actions’ effects:**  
   - **Calm (tap combo):** every 5 valid taps in 2s ⇒ **−6 Confusion**, **+2 Mood**.  
   - **Play (bubble mini‑game):** complete 10 pops in 12s ⇒ **−12 Confusion**, **+4 Fun**.  
   - **Snack (consumes item):** **−10 Confusion**, **+8 Hunger**.  
   - **Lullaby (skill, 30s CD):** **−18 Confusion over 8s**, **+10 Energy**.  
7. **Win conditions:** Confusion ≤ 10 at end **or** Mood ≥ 60 for 8s.  
8. **Lose conditions:** Confusion = 100 **or** time ends with Confusion > 50 → **City “destroyed”** (cartoon chaos).  
9. **Rewards (win):** +200–350 Coins, +40 Affection, **10%** chance **Rare Fragment**, buff **+10% idle (30 min)**.  
10. **Penalties (lose):** −5% Coins (cap −400), debuff **−10% idle (20 min)**, **min Mood 25 for 10 min** (prevents loops).  
11. **Safeguards:** **30 min cooldown** after any escape; no first‑login escape for the first 3 min of session.

---

## 8) Minigames
- **Tap Bubbles** (MVP): burst 10 bubbles in 12s to reduce Confusion and raise Fun.  
- **Drag Food** (future): drag food to mouth without dropping (Hunger++).  
- **Bath Rhythm** (future): tap in rhythm for Hygiene++.

---

## 9) Tech Stack & Dependencies
- **Flutter** (latest stable)  
- **Flame** (2D engine) + `flame_parallax`, `flame_bloc`, `flame_behaviors`  
- **State:** `flutter_bloc` + `flame_bloc`  
- **Storage (MVP):** `shared_preferences` (DreamFlow/local)  
- **Future:** Firebase (Auth, Firestore, Storage, Analytics), Remote Config  
- **Animations:** TexturePacker atlases (JSON/HJSON)  
- **CI (optional):** GitHub Actions for build & tests

**pubspec (excerpt):**
```yaml
dependencies:
  flame: ^1.15.0
  flame_parallax: ^0.3.0
  flame_bloc: ^1.7.0
  flame_behaviors: ^0.3.0
  flutter_bloc: ^8.1.0
  shared_preferences: ^2.2.3
```

---

## 10) Architecture & Project Structure
**Pattern:** Components (visual), Entities (stateful actors), Behaviors (logic), Blocs (UI-game state bridge).  

```
lib/
  game/
    chibikaijuu_game.dart
    world/                    # parallax, spawners, scene swaps
  domain/
    entities/                 # Kaijuu, Items, Fragments, Mascots
    components/               # KaijuuComponent, Shadow, Platform, GachaMachine
    behaviors/                # Decays, Sleep, IdleTick, Evolving,
                              # Interact*, MoodMonitor, EscapeController
  app/
    blocs/                    # KaijuuBloc, GachaBloc, MissionsBloc, CityEventBloc
    ui/                       # Flutter overlays (HUD, Gacha, Inventory, Missions, City HUD)
assets/
  sprites/
    kaijuu/
    env/
    city/
    ui/
```

---

## 11) Assets & Art Direction (Sizes & Atlases)
**Style:** cute flat 2D with “2.5D feel” via parallax layers and shadow ellipse.  

**Target logical canvas:** 360×640. Export assets at **2×** and scale down in‑game.  
- **Kaijuu on screen:** ~160×160 (export 320×320).  
- **Shadow:** 120×40 (export 240×80).  
- **Platform:** ~320×100 (export 640×200).  
- **Buttons:** icons 24–28 dp (min hit 44 dp).

**Kaijuu sprite sheets (PNG, 2×):**  
- `idle` (8f @0.12s), `eat` (10f @0.08s), `play` (10f @0.08s), `bath` (10f @0.08s),  
  `sleep` (8f @0.12s loop), `happy` (6f @0.08s), `sad` (6f @0.08s), `evolve` (12f @0.07s),  
  **emotes** (eyes/mouth overlays 32–64 px).

**Parallax – habitat:** `sky.png`, `clouds.png`, `hills.png`, `trees.png`, `platform.png`.  
**Parallax – city:** `city_sky.png`, `city_far.png`, `city_mid.png`, `city_near.png`.  
**Gacha:** machine front + mouth slot as separate sprite.  
**Atlases:** pack into **core** and **fx** atlases; keep **6–8 px padding** between UVs; predictable names.

**Palette (default Kaijuu):**  
- Skin `#66D27A`, Shadow Skin `#46B25E`, Belly/Face `#F2F7D8`, Horn `#FFD45E`, Cheeks `#FF9EB3`, Eyes `#1C1C1C` + highlight `#FFFFFF`.

**Naming:** `kaijuu_idle_0001.png` …; atlas JSON keys match code loaders.

---

## 12) Config & Parameters (Tuning Table)
| Parameter | Default | Range | Notes |
|---|---:|---:|---|
| `base_per_min` (coins/min) | 6 | 2–12 | idle baseline |
| `offline_cap_min` | 480 | 120–720 | 8h cap |
| Hunger/Fun/Hygiene decay | 8%/h | 5–12% | per hour |
| Energy awake/sleep | −4% / +20%/h | −2–−8 / +10–+30 | |
| Max Mood bonus | +20% | +10–+30 | added to idle |
| Idle upgrade per level | +5% | +3–+8 | ×1.25 cost |
| Pity start / Epic step / Leg. step | 20 / +0.5% / +0.1% | 10–30 / 0.2–1 / 0.05–0.2 | per roll after start |
| City event duration | 60s | 45–60s | |
| Confusion base rate | +12/min | 10–15/min | scales with level |
| Snack effect | −10 Conf., +8 Hunger | — | consumes 1 |
| Calm combo | −6 Conf. / 5 taps | — | 2s window |
| Lullaby | −18 Conf./8s, +10 Energy | CD 30s | ticking |
| Win cond. | Conf. ≤10 **or** Mood ≥60 for 8s | — | |
| Lose cond. | Conf. =100 **or** time ends & Conf. >50 | — | |
| Post‑win buff | +10% idle / 30 min | — | “Relief” |
| Post‑lose debuff | −10% idle / 20 min | — | “Sulky” |
| Mood floor after loss | 25 for 10 min | — | loop guard |
| Escape cooldown | 30 min | — | anti‑spam |

All constants centralized in a `Config` class for quick balancing.

---

## 13) Data Model & Persistence
**MVP (SharedPreferences keys):**
```json
{
  "coins": 1200,
  "affection": 80,
  "tickets": 2,
  "level": 7,
  "xp": 320,
  "xpToNext": 500,
  "stage": "juvenile",
  "hunger": 0.65,
  "fun": 0.70,
  "hygiene": 0.60,
  "energy": 0.40,
  "mood": 0.68,
  "idleBasePerMin": 6,
  "idleBonus": 0.25,
  "sleeping": false,
  "lastSeen": 1690003600,
  "buffs": ["relief"],
  "debuffs": [],
  "inventory": ["hat_pumpkin", "fragment_common", "ticket"],
  "pityCounter_bannerA": 7,
  "escapeCooldownUntil": 1690007200
}
```

**Future (Firebase-ready sketch):**
- `users/{uid}` (core profile, currencies)  
- `kaju_state` (attributes, stage, timers)  
- `inventory/{itemId}` (type, rarity, key)  
- `gacha_rolls/{rollId}` (banner, rarity, reward)  
- `missions/{dateKey}` (daily/weekly)  
Add Auth, Firestore rules, and Analytics events (retention, session length, conversion).

---

## 14) Testing Strategy
- **flame_test:** animation swaps (idle→eat), decay ticks, evolution thresholds.  
- **Bloc tests:** Gacha pity transitions, City event timers/actions, buff/debuff expiry.  
- **Golden tests:** HUD/overlays UI snapshots.  
- **Device tests:** memory usage, FPS stability, input latency on low‑end Android.

---

## 15) Build & Run
**Flutter CLI:**
```bash
flutter pub get
flutter run -d chrome    # Web preview
flutter run -d android   # Android device/emulator
flutter run -d ios       # iOS (macOS + Xcode)
```

**DreamFlow:**
1) Create a Flutter project.  
2) Add dependencies in `pubspec.yaml`.  
3) Import assets following `assets/` structure and register in `pubspec.yaml`.  
4) Add code under `lib/` as per structure.  
5) Use DreamFlow Preview/Deploy.

---

## 16) Roadmap
**Week 1 (MVP‑A):** Habitat scene, Kaijuu core (idle/happy/sad/sleep), attributes & decay, idle/offline, HUD, Inventory, Gacha MVP (1 banner).  
**Week 2 (MVP‑B):** Evolution (Baby→Juvenile), **Escape to the City** event, Idle upgrades, polish and basic analytics hooks.  
**Next:** Missions, additional minigames, seasonal banners, Firebase save/AB tests, cosmetics sets, mascots.

---

## 17) License & Credits
- **License:** MIT (recommended) or Apache‑2.0.  
- **Credits:** Game design & development by **Feltz Alexandre (ChibiKaijuu)** with technical collaboration.

---

## 18) FAQ
- **Web build?** Yes (Flame supports Web); mind asset sizes & audio.  
- **Backend required?** Not for MVP (local storage).  
- **Skins?** Swap atlas files to switch palettes & accessories.  

---

# 🇧🇷 Versão em Português

## 0) Sumário
1. Visão & Pilares  
2. Loop de Jogabilidade  
3. Barras, Humor & Idle/Offline  
4. Progressão & Evolução  
5. Economia (Fontes & Gastos)  
6. Sistema de Gacha (Chances, Pity, UX)  
7. **Fuga para a Cidade** (Lógica Completa)  
8. Minijogos  
9. Stack Técnico & Dependências  
10. Arquitetura & Estrutura do Projeto  
11. Assets & Direção de Arte (Tamanhos & Atlases)  
12. Config & Parâmetros (Tabela de Tuning)  
13. Modelo de Dados & Persistência (MVP & Firebase‑ready)  
14. Estratégia de Testes  
15. Como Rodar (Flutter CLI & DreamFlow)  
16. Roadmap (MVP → Pós‑MVP)  
17. Licença & Créditos  
18. FAQ

---

## 1) Visão & Pilares
**Fantasia:** criar e cuidar de um Kaijuu fofo, mantê‑lo feliz, evoluir e colecionar.  
**Pilares:**  
- **Cuidado + Idle:** sessões curtas com ganhos offline significativos.  
- **Progressão Clara:** estágios, upgrades e missões.  
- **Coleção:** cápsulas gacha, skins, mascotes.  
- **Risco Divertido:** se o Humor cair, o Kaijuu pode **fugir** (mini‑game caótico, porém fofinho).

---

## 2) Loop de Jogabilidade
1) **Cuidar** (comer/brincar/banho/dormir) → ganha **Afeto/XP**.  
2) **Coletar idle** (moedas por minuto com multiplicadores).  
3) **Gastar** em upgrades, consumíveis e **gacha**.  
4) **Abrir cápsulas:** cosméticos, boosters, fragmentos, mascotes.  
5) **Evoluir** para novo estágio (visual + passivos mais fortes).  
6) Repetir.

---

## 3) Barras, Humor & Idle/Offline
**Barras:** Fome, Diversão, Higiene, Energia (0–100).  
**Humor:** média ponderada (Fome 30%, Diversão 30%, Higiene 20%, Energia 20%).  
- Humor alto (≥90) → até **+20% de bônus idle**.  
- Humor muito baixo (≤20 por tempo contínuo) → pode disparar **Fuga**.

**Decaimentos (padrões):**  
- Fome/Diversão/Higiene: **−8%/hora**.  
- Energia: **−4%/h** acordado; **+20%/h** dormindo.

**Fórmula idle/offline:**  
```
ganho_idle = base_por_min * (1 + bonus_idle + bonus_humor + bonus_upgrades) * minutos_offline (cap)
```
- `base_por_min = 6` moedas/min (padrão)  
- `bonus_humor` até +0.20 com Humor alto  
- `cap_offline = 480 min` (8h)

---

## 4) Progressão & Evolução
**Estágios:** Bebê → Juvenil → Adulto → Raro/Lendário (visual + bônus).  
**Exemplos de requisitos:**  
- → Juvenil: Nível ≥ 5, Afeto ≥ 80, **3x Fragmentos Comuns**  
- → Adulto: Nível ≥ 15, Afeto ≥ 300, **2x Fragmentos Raros**  
- → Raro/Lendário: **Catalisador** do gacha + Humor médio ≥ 80% por 3 dias  
**Efeito:** cada estágio aumenta ganhos idle (ex.: **+15% por estágio**).

---

## 5) Economia (Fontes & Gastos)
**Moedas/Itens:** Moedas (soft), Afeto (social), Tickets, Fragmentos (Comum/Raro/Épico/Lendário), Boosters, Cosméticos, Mascotes.  

**Fontes:**  
- Moedas idle por minuto (afetadas por Humor e upgrades).  
- Ações (comer/brincar/banho/dormir) dão pequenas quantias de moedas/afeto/XP.  
- **Missões diárias/semanais** e **conquistas** dão Tickets/Fragmentos.  
- Eventos (ex.: sucesso na Cidade) dão recompensas extras.

**Gastos:**  
- **Upgrades** (multiplicadores idle), **consumíveis**, **gacha**, **cosméticos**.  

**Curva de upgrade:** 10 níveis, **+5%** por nível, custo cresce **×1.25**.

---

## 6) Sistema de Gacha (Chances, Pity, UX)
**Raridades & chances:** Comum 60%, Incomum 25%, Raro 10%, Épico 4%, Lendário 1%.  
**Pity:** após **20 giros** sem Épico/Lendário, soma **+0.5% Épico** e **+0.1% Lendário** por giro até sair.  
**Banners:** sazonais; itens temáticos com “focus” dentro da raridade.  
**UX:** inserir “moeda” → girar catraca → cápsula cai → suspense → recompensa (Equipar/Usar, Abrir outro).

---

## 7) 🚨 Fuga para a Cidade (Lógica Completa)
**Gatilho:** Humor ≤ 20 por **25s totais** (com **15s** de janela de aviso “Irritado”).  

**Fluxo:**  
1. **Monitor de Humor** ativo continuamente.  
2. Se Humor ≤ 20 por 15s → estado **Irritado** (borda piscando, SFX curto).  
3. Se permanecer ≤ 20 por 25s (e sem cooldown) → **Fuga**.  
4. Troca para **parallax da Cidade**; ativa **HUD do Evento**:  
   - **Barra de Confusão** (0–100), **Cronômetro** (45–60s), Ações: **Acalmar**, **Brincar**, **Snack**, **Ninar**.  
5. **Caos crescente:** `confusao += 12/min` (mais rápido se Humor < 10 → +50%).  
6. **Efeitos das ações:**  
   - **Acalmar (combo de taps):** a cada 5 taps válidos em 2s ⇒ **−6 Confusão**, **+2 Humor**.  
   - **Brincar (mini‑game de bolhas):** estoure 10 em 12s ⇒ **−12 Confusão**, **+4 Diversão**.  
   - **Snack (consome item):** **−10 Confusão**, **+8 Fome**.  
   - **Ninar (skill, CD 30s):** **−18 Confusão em 8s**, **+10 Energia**.  
7. **Vitória:** Confusão ≤ 10 ao final **ou** Humor ≥ 60 por 8s.  
8. **Derrota:** Confusão = 100 **ou** tempo acaba com Confusão > 50 → **Cidade “destruída”** (caos cartoon).  
9. **Recompensas (vitória):** +200–350 Moedas, +40 Afeto, **10%** chance **Fragmento Raro**, buff **+10% idle (30 min)**.  
10. **Penalidades (derrota):** −5% Moedas (cap −400), debuff **−10% idle (20 min)**, **Humor mínimo 25 por 10 min** (anti‑loop).  
11. **Segurança:** **Cooldown de 30 min** após qualquer fuga; sem fuga nos **3 min** iniciais da primeira sessão do dia.

---

## 8) Minijogos
- **Tap Bubbles** (MVP): estoure 10 bolhas em 12s para reduzir Confusão e aumentar Diversão.  
- **Arrastar Comida** (futuro): levar comida à boca sem cair (Fome++).  
- **Banho Ritmo** (futuro): toque no ritmo para Higiene++.

---

## 9) Stack Técnico & Dependências
- **Flutter** (estável mais recente)  
- **Flame** (2D) + `flame_parallax`, `flame_bloc`, `flame_behaviors`  
- **Estado:** `flutter_bloc` + `flame_bloc`  
- **Storage (MVP):** `shared_preferences` (DreamFlow/local)  
- **Futuro:** Firebase (Auth, Firestore, Storage, Analytics), Remote Config  
- **Animações:** TexturePacker (JSON/HJSON)  
- **CI (opcional):** GitHub Actions

**pubspec (trecho):**
```yaml
dependencies:
  flame: ^1.15.0
  flame_parallax: ^0.3.0
  flame_bloc: ^1.7.0
  flame_behaviors: ^0.3.0
  flutter_bloc: ^8.1.0
  shared_preferences: ^2.2.3
```

---

## 10) Arquitetura & Estrutura do Projeto
**Padrão:** Components (visual), Entities (estado), Behaviors (lógica), Blocs (ponte UI↔jogo).  

```
lib/
  game/
    chibikaijuu_game.dart
    world/                    # parallax, spawners, troca de cenas
  domain/
    entities/                 # Kaijuu, Itens, Fragmentos, Mascotes
    components/               # KaijuuComponent, Shadow, Platform, GachaMachine
    behaviors/                # Decays, Sleep, IdleTick, Evolving,
                              # Interact*, MoodMonitor, EscapeController
  app/
    blocs/                    # KaijuuBloc, GachaBloc, MissionsBloc, CityEventBloc
    ui/                       # Overlays Flutter (HUD, Gacha, Inventário, Missões, Cidade)
assets/
  sprites/
    kaijuu/
    env/
    city/
    ui/
```

---

## 11) Assets & Direção de Arte (Tamanhos & Atlases)
**Estilo:** 2D fofo com sensação “2.5D” via parallax e sombra elíptica.  

**Canvas lógico:** 360×640. Exporte em **2×** e escale para baixo no jogo.  
- **Kaijuu em tela:** ~160×160 (exporte 320×320).  
- **Sombra:** 120×40 (exporte 240×80).  
- **Plataforma:** ~320×100 (exporte 640×200).  
- **Botões:** ícones 24–28 dp (hit 44 dp).

**Sprites do Kaijuu (PNG, 2×):**  
- `idle` (8f @0.12s), `eat` (10f @0.08s), `play` (10f @0.08s), `bath` (10f @0.08s),  
  `sleep` (8f @0.12s loop), `happy` (6f @0.08s), `sad` (6f @0.08s), `evolve` (12f @0.07s),  
  **emotes** (olhos/boca 32–64 px).

**Parallax – habitat:** `sky.png`, `clouds.png`, `hills.png`, `trees.png`, `platform.png`.  
**Parallax – cidade:** `city_sky.png`, `city_far.png`, `city_mid.png`, `city_near.png`.  
**Gacha:** máquina frontal + boca separada.  
**Atlases:** **core** e **fx**; **padding 6–8 px**; nomes previsíveis.

**Paleta (Kaijuu padrão):**  
- Pele `#66D27A`, Sombra Pele `#46B25E`, Barriga/Rosto `#F2F7D8`, Chifre `#FFD45E`, Bochecha `#FF9EB3`, Olhos `#1C1C1C` + brilho `#FFFFFF`.

**Nomeação:** `kaijuu_idle_0001.png` …; chaves do atlas batem com os loaders.

---

## 12) Config & Parâmetros (Tabela de Tuning)
| Parâmetro | Padrão | Faixa | Observações |
|---|---:|---:|---|
| `base_por_min` (moedas/min) | 6 | 2–12 | baseline idle |
| `cap_offline_min` | 480 | 120–720 | 8h |
| Decaimento Fome/Diversão/Higiene | 8%/h | 5–12% | por hora |
| Energia acordado/dormindo | −4% / +20%/h | −2–−8 / +10–+30 | |
| Bônus máx. de Humor | +20% | +10–+30 | somado ao idle |
| Upgrade idle por nível | +5% | +3–+8 | custo ×1.25 |
| Pity start / step épico / lend. | 20 / +0.5% / +0.1% | 10–30 / 0.2–1 / 0.05–0.2 | pós‑início |
| Duração do evento cidade | 60s | 45–60s | |
| Taxa base de confusão | +12/min | 10–15/min | escala com nível |
| Snack | −10 Conf., +8 Fome | — | consome 1 |
| Combo Acalmar | −6 Conf. / 5 taps | — | janela 2s |
| Ninar | −18 Conf./8s, +10 Energia | CD 30s | ticking |
| Vitória | Conf. ≤10 **ou** Humor ≥60 por 8s | — | |
| Derrota | Conf. =100 **ou** tempo acaba & Conf. >50 | — | |
| Buff pós‑vitória | +10% idle / 30 min | — | “Alívio” |
| Debuff pós‑derrota | −10% idle / 20 min | — | “Amuado” |
| Piso de Humor (derrota) | 25 por 10 min | — | anti‑loop |
| Cooldown de fuga | 30 min | — | anti‑spam |

Todos os **constantes** centralizados em uma classe `Config` para tuning rápido.

---

## 13) Modelo de Dados & Persistência
**MVP (SharedPreferences):**
```json
{
  "moedas": 1200,
  "afeto": 80,
  "tickets": 2,
  "nivel": 7,
  "xp": 320,
  "xpProx": 500,
  "estagio": "juvenil",
  "fome": 0.65,
  "diversao": 0.70,
  "higiene": 0.60,
  "energia": 0.40,
  "humor": 0.68,
  "idleBasePorMin": 6,
  "idleBonus": 0.25,
  "dormindo": false,
  "ultimoVisto": 1690003600,
  "buffs": ["alivio"],
  "debuffs": [],
  "inventario": ["hat_pumpkin", "fragmento_comum", "ticket"],
  "pity_bannerA": 7,
  "cooldownFugaAte": 1690007200
}
```

**Futuro (Firebase):**
- `users/{uid}` (perfil e moedas)  
- `kaju_state` (barras/estágio/tempos)  
- `inventory/{itemId}` (tipo, raridade, chave)  
- `gacha_rolls/{rollId}` (banner, raridade, recompensa)  
- `missions/{dateKey}` (diárias/semanais)  
Adicionar Auth, regras do Firestore e Analytics.

---

## 14) Estratégia de Testes
- **flame_test:** trocas de animação (idle→eat), decaimentos, evolução.  
- **Tests de Bloc:** pity do gacha, timers/ações da Cidade, expiração de buffs/debuffs.  
- **Golden tests:** HUD/overlays.  
- **Device tests:** memória, FPS, latência de input em Android low‑end.

---

## 15) Como Rodar
**Flutter CLI:**
```bash
flutter pub get
flutter run -d chrome    # Web
flutter run -d android   # Android
flutter run -d ios       # iOS
```

**DreamFlow:**
1) Crie o projeto Flutter.  
2) Adicione dependências no `pubspec.yaml`.  
3) Importe assets conforme `assets/` e referencie no `pubspec.yaml`.  
4) Cole o código em `lib/` conforme a estrutura.  
5) Use Preview/Deploy do DreamFlow.

---

## 16) Roadmap
**Semana 1 (MVP‑A):** Habitat, Kaijuu core (idle/feliz/triste/dormir), barras & decaimento, idle/offline, HUD, Inventário, Gacha MVP (1 banner).  
**Semana 2 (MVP‑B):** Evolução (Bebê→Juvenil), **Fuga para a Cidade**, Upgrades idle, polimento e analytics básicos.  
**Depois:** Missões, minijogos adicionais, banners sazonais, Firebase save/experimentos, sets de cosméticos e mascotes.

---

## 17) Licença & Créditos
- **Licença:** MIT (recomendada) ou Apache‑2.0.  
- **Créditos:** Design e desenvolvimento por **Feltz Alexandre (ChibiKaijuu)** com colaboração técnica.

---

## 18) FAQ
- **Build Web?** Sim (Flame suporta Web); atenção a tamanho de assets e áudio.  
- **Backend obrigatório?** Não no MVP (storage local).  
- **Skins?** Troque arquivos de atlas para mudar paletas e acessórios.

---
