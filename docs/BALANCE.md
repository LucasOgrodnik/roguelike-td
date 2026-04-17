# Balance Reference — Tower Defense Roguelike
> Référence mathématique pour l'équilibrage. Inspiré de League of Legends (gold efficiency, power budget) et Element TD 2 (gem synergy, DPS curves, tower archetypes).

---

## 1. Philosophie de design

| Principe | Objectif |
|----------|----------|
| **Lisibilité** | Chaque chiffre doit être compréhensible par le joueur sans calculatrice |
| **Tension économique** | Le joueur doit *toujours* manquer légèrement de gold pour construire ce qu'il veut |
| **Montée en pression** | Une vague perdue doit sentir la faute du joueur, pas du hasard |
| **Courbe exponentielle des ennemis** | La difficulté ne doit jamais plafonner — mais ne doit pas spike brutalement |
| **Gold efficiency** | Chaque achat doit avoir un "ratio qualité/gold" mesurable (concept LoL) |
| **Power budget** | Chaque tour a un budget total. L'utilité (slow, AoE, buff) coûte du DPS brut |

---

## 2. Modèle de santé des vagues

### 2.1 HP total d'une vague (Wave Health Budget)

```
HP_basic   = 10 × (1 + wave × 0.15)^wave   ← croissance exponentielle douce
HP_runner  = HP_basic × 0.5
HP_tank    = HP_basic × 4.0
HP_boss    = HP_basic × 8.0
```

**Valeurs actuelles vs recommandées :**

| Vague | HP Basic actuel | HP Basic recommandé | Écart |
|-------|----------------|---------------------|-------|
| 1     | 10             | 10                  | 0%    |
| 5     | 10             | 20                  | +100% |
| 10    | 10             | 40                  | +300% |
| 15    | 10             | 80                  | +700% |
| 20    | 10             | 160                 | —     |

> ⚠️ **Problème actuel** : le HP des ennemis ne scale PAS avec les vagues. Référence cible :
> `hp_scaled = base_hp × pow(1.15, wave - 1)`

### 2.2 HP pool total d'une vague

```
N_basic(w)  = 3 + w × 2
N_runner(w) = max(0, w - 2)           (débloqué vague 3)
N_tank(w)   = max(0, (w - 4) / 2 + 1) (débloqué vague 5)
N_boss(w)   = 1 si w % 5 == 0, sinon 0

HP_pool(w) = N_basic × HP_basic
           + N_runner × HP_runner
           + N_tank   × HP_tank
           + N_boss   × HP_boss
```

**Exemple vague 10 (valeurs recommandées) :**
```
N_basic=23, N_runner=8, N_tank=4, N_boss=1
HP_basic=40, HP_runner=20, HP_tank=160, HP_boss=320

HP_pool = 23×40 + 8×20 + 4×160 + 1×320
        = 920 + 160 + 640 + 320
        = 2 040 HP
```

### 2.3 Stats ennemis de base

| Type   | HP  | Speed | Gold | Apparition       | Spéciale                        |
|--------|-----|-------|------|------------------|---------------------------------|
| Basic  | 10  | 50    | 5    | Vague 1          | —                               |
| Runner | 5   | 125   | 8    | Vague 3          | Rapide, fragile                 |
| Tank   | 40  | 25    | 20   | Vague 5          | Lent, résistant                 |
| Boss   | 80  | 30    | 50   | Toutes les 5 vagues | Spawn 3 minions à 50% HP     |

> Règle gold reward : `gold = HP × 0.5` (Basic = 10 HP → 5g)

---

## 3. DPS requis pour tenir une vague

### 3.1 Fenêtre de temps disponible

```
Spawn_interval(w) = max(0.3, 1.0 - w × 0.05)
Time_to_cross     = path_length / enemy_speed    ← dépend de la map (~5-8 sec)
Window(w)         = N_enemies(w) × Spawn_interval(w) + Time_to_cross
```

### 3.2 DPS requis

```
DPS_required(w) = HP_pool(w) / Window(w)
```

**Exemple vague 10 :**
```
Window(10) ≈ (23+8+4+1) × 0.5 + 6 = 18 + 6 = 24 sec
DPS_required = 2040 / 24 ≈ 85 DPS
```

### 3.3 Règle empirique (inspiré Element TD 2)

```
DPS_required(w) ≈ 5 × w^1.6
```

| Vague | DPS requis (formule) |
|-------|---------------------|
| 1     | 5                   |
| 5     | 47                  |
| 10    | 158                 |
| 15    | 320                 |
| 20    | 524                 |

### 3.4 Temps de trajet ennemi

```
T = longueur_chemin / (speed × (1 - slow_total))
```

Sur une map easy (~12 cases, ~192px de chemin) :
- Basic : 192 / 50 = 3.84s
- Runner : 192 / 125 = 1.54s
- Tank : 192 / 25 = 7.68s

---

## 4. DPS des tours (Tower DPS Model)

### 4.1 DPS brut

```
DPS_raw = damage × fire_rate
```

**Valeurs actuelles :**

| Tour     | Damage | Fire Rate | DPS brut | Cost | DPS/Gold |
|----------|--------|-----------|----------|------|----------|
| Turret   | 5      | 1.0       | 5.0      | 50   | 0.10     |
| Slow     | 5      | 1.0       | 5.0      | 75   | 0.067    |
| AoE      | 5      | 1.0       | 5.0×N*   | 100  | variable |
| Trap     | 15     | 0.33      | 5.0      | 60   | 0.083    |
| Buff     | —      | —         | +3 DPS†  | 80   | variable |

*N = ennemis dans le rayon AoE (30px)
†Par tour buffée dans le rayon 50px

### 4.2 Valeurs recommandées (Power Budget)

Règle LoL du "stat stick" : si une tour a de l'utilité (slow, buff, AoE), elle doit payer en DPS brut ou en coût.

| Tour   | Damage | Fire Rate | Portée | Coût | DPS brut | Justification                                      |
|--------|--------|-----------|--------|------|----------|----------------------------------------------------|
| Turret | 8      | 1.2/s     | 70     | 50   | 9.6      | Baseline DPS, bon vs single target                 |
| Slow   | 4      | 0.8/s     | 60     | 60   | 3.2      | DPS faible car 50% slow ≈ ×2 temps de tir voisins  |
| AoE    | 4      | 0.7/s     | 50     | 75   | 2.8×N    | Forte contre groupes, portée réduite               |
| Trap   | 20     | 0.33/s    | 25     | 35   | 6.7/ennemi | Gros burst, jetable, chemin uniquement           |
| Buff   | 0      | —         | 80     | 80   | 0        | +20% dmg, +15% atk/s (% scale bien en late)       |

### 4.3 DPS effectif (multiplicateurs d'utilité)

```
DPS_eff = DPS_brut × crit_mult × aoe_mult × slow_mult
                   × bounce_mult × burn_mult × chain_mult × multishot_mult
```

| Facteur        | Formule                                                        |
|----------------|----------------------------------------------------------------|
| crit_mult      | 1 + crit_chance  (crit = ×2, donc bonus = +crit_chance)       |
| aoe_mult       | avg_enemies_hit  (typiquement 2-4 selon densité de la vague)  |
| slow_mult      | 1 / (1 - slow_amount)  — temps d'exposition supplémentaire    |
| bounce_mult    | 1 + bounce_count × 0.8  (rendement décroissant par rebond)    |
| burn_mult      | 1 + (burn_dps × burn_duration) / damage                       |
| chain_mult     | 1 + chain_count × chain_damage_ratio                          |
| multishot_mult | 1 + extra_shots × (avg_targets / max_targets)                 |

### 4.4 DPS effectif avec crit (LoL : "expected value")

```
DPS_crit = damage × fire_rate × (1 + crit_chance × 1.0)
		 = DPS_raw × (1 + crit_chance)
```

**Exemple : Turret + Topaz Flawless (crit_chance = 0.36)**
```
DPS_crit = 5 × 1.0 × (1 + 0.36) = 6.8 DPS  (+36%)
```

### 4.5 DPS effectif Slow Tower (Enemy Time-in-Range)

Le slow augmente la durée pendant laquelle un ennemi reste dans la portée des tours voisines :

```
Time_in_range_normal = range × 2 / speed
Time_in_range_slowed = range × 2 / (speed × (1 - slow_amount))

Multiplier_slow = 1 / (1 - slow_amount)
```

**Avec slow = 0.5 :** `multiplier = 1 / 0.5 = ×2.0` sur la durée d'exposition
→ La Slow Tower double la fenêtre de tir de toutes les tours adjacentes.

### 4.6 Valeur en gold d'une Slow Tower (concept LoL Gold Efficiency)

```
Valeur_buff = DPS_voisins × (multiplier - 1) × gold_per_DPS
```
Avec `gold_per_DPS` ≈ `1 / 0.10 = 10 gold/DPS` (ratio Turret)
et des voisins ayant en moyenne 10 DPS :
```
Valeur_buff = 10 × 1.0 × 10 = 100 gold de valeur
```
La Slow Tower coûte 75 gold → **gold-efficient** si ≥1 tour adjacente.

---

## 5. Économie (Gold Model)

### 5.1 Revenu par vague

```
Gold_wave(w) = Σ (gold_reward_i pour chaque ennemi tué)
			 ≈ N_basic×5 + N_runner×8 + N_tank×20 + N_boss×50
```

| Vague | Gold estimé | Gold cumulé (départ 100g inclus) |
|-------|-------------|----------------------------------|
| 1     | 25          | 125                              |
| 2     | 35          | 160                              |
| 3     | 53          | 213                              |
| 5     | 95          | ~443                             |
| 10    | 240         | ~1 300                           |
| 15    | 410         | ~2 800                           |
| 20    | 570         | ~4 900                           |

### 5.2 Courbe de gold cumulé recommandée

Inspiré Element TD 2 — le joueur doit pouvoir s'acheter environ **1 tour par vague** dans les vagues précoces, puis seulement améliorer (gems) dans les vagues tardives.

```
Gold_cumul(w) ≈ 100 + 120 × w  (linéaire comme cible)
```

### 5.3 Coût moyen d'un slot de défense

```
Cout_moyen_tour = (50+60+75+35+80) / 5 = 60 gold (valeurs recommandées)
```

→ Le joueur peut théoriquement acheter **~1 tour tous les 1-2 vagues** avec le gold actuel.

### 5.4 Règle d'équilibre économique

```
Le coût d'une tour doit = DPS_apporté × 10
```

| Tour   | DPS brut | Coût théorique | Coût recommandé | Verdict                     |
|--------|----------|----------------|-----------------|-----------------------------|
| Turret | 9.6      | ~96 gold       | 50              | Baseline volontairement fort |
| Slow   | 3.2+buff | ~80 gold       | 60              | Valeur via synergie          |
| AoE    | 2.8×N    | 80-120 gold    | 75              | Selon densité vague          |
| Trap   | 6.7      | ~67 gold       | 35              | Jetable, contrainte placement|
| Buff   | +20%/tour| 60-90 gold     | 80              | Rentable à partir de 2 voisins|

### 5.5 Recommandations économie

1. **Coûts différenciés** (35-80g) pour créer des choix économiques — fait dans les valeurs recommandées.
2. **Bonus de vague** : `10g + 5g × wave` pour stabiliser le revenu.
3. **Système de vente** : remboursement à 70% du coût d'achat.
4. **Coût croissant anti-spam** : chaque tour du même type coûte 10% de plus (optionnel).

---

## 6. Système de gemmes

### 6.1 Valeurs recommandées par tier

Principe : chaque gemme T1 doit apporter ~15-25% de DPS équivalent pour être un choix viable.
Scaling super-linéaire : **T1 = base, T2 = base × 2.5, T3 = base × 5** (récompense la combinaison).

| Gemme      | Stat          | T1      | T2       | T3       | Notes                              |
|------------|---------------|---------|----------|----------|------------------------------------|
| Ruby       | damage        | +2      | +5       | +10      | Nerfé vs actuel, scale bien en late |
| Sapphire   | fire_rate     | +0.15   | +0.35    | +0.70    | Buff massif, vrai impact           |
| Emerald    | range         | +12     | +30      | +60      | Stratégique en late                |
| Topaz      | crit_chance   | +0.08   | +0.20    | +0.40    | 40% crit T3 = viable endgame       |
| Amethyst   | slow_amount   | +0.10   | +0.25    | +0.50    | Fort en synergie                   |
| Tourmaline | bounce_count  | +1      | +2       | +4       | Unique: multi-cible via rebond     |
| Citrine    | extra_shots   | +1      | +1       | +2       | Nerfé fort : T2 ne gagne rien      |
| Onyx       | burn_duration | +1.5s   | +3.5s    | +7s      | DoT scale avec les dégâts tour     |
| Zircon     | chain_count   | +1      | +2       | +4       | Chaînes + damage ratio monte       |

### 6.2 Valeur gold des gemmes (sur Turret recommandé : 8 dmg, 1.2 atk/s = 9.6 DPS)

| Gem         | Tier 1     | Tier 2     | Tier 3     | Note              |
|-------------|------------|------------|------------|-------------------|
| Ruby        | ~24g       | ~60g       | ~120g      | Solide et lisible |
| Sapphire    | ~10g       | ~24g       | ~50g       | Contextuel        |
| Emerald     | ~5g*       | ~10g*      | ~15g*      | Situationnel      |
| Topaz       | ~8g        | ~19g       | ~38g       | Contexte crit     |
| Amethyst    | ~20g†      | ~50g†      | ~100g†     | Fort en synergie  |
| Tourmaline  | ~10g‡      | ~20g‡      | ~40g‡      | Multi-ennemis     |
| Citrine     | +1 tir     | +1 tir     | +2 tirs    | Besoin de cibles  |
| Onyx        | DoT        | DoT        | DoT        | DPS différé       |
| Zircon      | Chain      | Chain      | Chain      | Densité ennemis   |

*Emerald : vaut plus si la range est le facteur limitant
†Amethyst : avec 2 tours voisines à 10 DPS chacune
‡Tourmaline : sur une tour à 5 DPS avec 3 ennemis groupés

> **Règle absolue** : aucune gem ne doit valoir > 200 gold à Tier 1 (brise l'économie).

### 6.3 Slow Amethyst — Valeur indirecte

Impossible à noter en DPS direct. Utiliser le **multiplicateur d'exposition** :
```
Valeur ≈ DPS_tours_voisines × (1/(1-slow_amount) - 1) × 10
```

### 6.4 Affinités gemme/tour (inspiré Element TD 2)

| Combo                   | Synergie | Explication                                              |
|-------------------------|----------|----------------------------------------------------------|
| Turret + Ruby + Topaz   | S        | Gros crits single-target = anti-boss                     |
| Turret + Citrine        | A        | Multishot + base DPS = bon vs groupes                    |
| Slow + Tourmaline       | S        | Rebond propage le slow à plusieurs ennemis               |
| Slow + Amethyst         | A        | Empilement slow = ennemis quasi-immobiles                |
| AoE + Onyx              | S        | Brûlure appliquée à tout le groupe = DPS massif          |
| AoE + Zircon            | A        | Chaînes depuis le point d'impact = cleave énorme         |
| Buff + Emerald          | A        | Plus de portée buff = plus de tours buffées              |
| Trap + Ruby             | S        | ×3 damage multiplié par Ruby = burst dévastateur         |
| Trap + Onyx             | A        | Burst + brûlure = zone de mort                           |
| Turret + Sapphire       | B        | Cadence seule = linéaire, pas de synergie multiplicative |

---

## 7. Modèle de difficulté

### 7.1 Multiplicateurs par mode

```
Easy   : enemy_hp × 0.7,  gold_reward × 1.2,  player_hp × 1.5
Normal : enemy_hp × 1.0,  gold_reward × 1.0,  player_hp × 1.0  (référence)
Hard   : enemy_hp × 1.5,  gold_reward × 0.9,  player_hp × 0.75
```

### 7.2 Relation difficulté / vague maximale attendue

```
Easy   → vague 15-20
Normal → vague 10-15
Hard   → vague 7-12
```

### 7.3 Arms Race — Zone de flow

Le jeu doit maintenir une tension constante entre la montée en puissance du joueur et celle des ennemis.

```
Puissance_joueur(w)  = somme_tours(DPS_eff) + gemmes
Puissance_ennemis(w) = HP_pool(w) / temps_de_trajet(w)

Ratio_idéal = Puissance_joueur / Puissance_ennemis = 1.1 à 1.3

< 1.0 → le joueur perd des vies = tension (OK ponctuellement)
> 1.5 → trop facile = ennui (zone de flow brisée)
```

*(Concept de flow : Mihaly Csikszentmihalyi)*

### 7.4 Leviers de difficulté

| Levier                | Effet sur le ratio                |
|-----------------------|-----------------------------------|
| +HP ennemis par vague | Baisse le ratio progressivement   |
| +Nombre ennemis       | Baisse ratio (linéaire)           |
| +Speed ennemis        | Baisse ratio (moins de temps)     |
| Gemme T3 obtenue      | Boost ponctuel joueur             |
| Nouvelle tour placée  | Boost permanent joueur            |
| Boss wave             | Spike de difficulté               |

---

## 8. Buff Tower — Modèle de valeur

### 8.1 Rayon vs nombre de tours buffées

Avec un rayon de 80px (valeur recommandée) et des tours espacées de ~32px (1 tile) :
```
N_tours_buffées ≈ π × (80/32)² ≈ 19.6  →  ~6-10 tours en pratique
```

### 8.2 Valeur totale du buff

```
DPS_bonus_total = N × (damage_bonus% × DPS_tour + fire_rate_bonus% × DPS_tour)
			   = N × (0.20 + 0.15) × DPS_voisin
			   = N × 0.35 × DPS_voisin

Valeur_gold = N × 0.35 × DPS_voisin × 10
```

Avec N=3 tours voisines à 9.6 DPS chacune : **~100 gold de valeur** pour 80 gold investis → **gold-efficient à partir de 2 tours voisines**.

---

## 9. Paramètres de scaling recommandés

### 9.1 Fonctions de scaling (courbes)

```
Linéaire     : f(w) = base + w × k              ← prévisible, s'use vite
Quadratique  : f(w) = base × (1 + k×w)²         ← bonne tension mid-game
Exponentielle: f(w) = base × r^w                ← tension en fin de game
Hybride      : f(w) = base × (1.1^w) + w × 5   ← LoL / Element TD 2
```

### 9.2 Scaling recommandé par stat

| Stat ennemi    | Courbe recommandée          | Coefficient |
|----------------|-----------------------------|-------------|
| HP Basic       | `10 × 1.15^(w-1)`           | r = 1.15    |
| HP Boss        | `80 × 1.20^(w//5 - 1)`      | r = 1.20    |
| Speed          | Constant (ou +1% / 3 vagues)| stable      |
| Nb ennemis     | `3 + w × 2` (linéaire)      | k = 2       |
| Spawn interval | `max(0.3, 1.0 - w×0.05)`    | min = 0.3   |

### 9.3 Soft cap (LoL : diminishing returns)

Pour éviter que les gems rendent le jeu trivial au max :
```
DPS_effective = DPS_raw × (1 - e^(-DPS_raw / DPS_cap))
```
Avec `DPS_cap = 50` : au-delà de 50 DPS brut, chaque point supplémentaire apporte moins.

> Contraintes à respecter : slow total plafonné à 80%, burn non stackable (1 seul actif par ennemi), multishot avec rendement décroissant.

---

## 10. KPIs d'équilibrage à surveiller

| Métrique                        | Cible saine        | Formule               |
|---------------------------------|--------------------|-----------------------|
| Vague moyenne de fin de partie  | 12-18              | MetaProgression       |
| % de parties perdues ≤ vague 5  | < 15%              | trop dur au début     |
| % de parties atteignant vague 20| < 10%              | plafond de fin jeu    |
| Gold dépensé / Gold gagné       | 85-95%             | économie tendue       |
| Tours achetées par vague        | 0.8 - 1.2          | rythme d'achat        |
| Gem type le + utilisé           | Ruby               | normal (damage = roi) |
| Gem type le - utilisé           | Sapphire           | à revaloriser         |

---

## 11. Checklist d'équilibrage

### Globale
- [ ] Chaque tour a un niche clair où elle est la meilleure option
- [ ] Aucune tour n'est strictement supérieure à une autre à coût égal
- [ ] Les gemmes T1 ont toutes un impact perceptible (~15-25% DPS équiv)
- [ ] La combinaison (T2, T3) est toujours désirable vs garder 2 T1 séparées
- [ ] Le joueur ne peut pas AFK après la vague 10
- [ ] Les boss représentent un spike de difficulté sans être injouables
- [ ] L'or gagné par vague correspond à 1-2 décisions d'achat significatives
- [ ] Le slow ne rend pas les ennemis immobiles (cap à ~80% slow total)
- [ ] Le multishot ne scale pas linéairement à l'infini
- [ ] Le burn ne peut pas se stacker infiniment (1 seul burn actif par ennemi)

### Avant d'ajouter une tour
- [ ] DPS brut calculé et positionné dans le tableau section 4
- [ ] Coût = DPS × 10 (ou justifié sinon)
- [ ] Ne rend pas les autres tours obsolètes

### Avant d'ajouter un type d'ennemi
- [ ] HP pool ajouté à la formule `HP_pool(w)` section 2.2
- [ ] Gold reward = `HP × 0.5`
- [ ] Speed testée contre le slow et le range des tours

### Avant de modifier une gemme
- [ ] Recalculer la valeur gold section 6
- [ ] Vérifier que Ruby reste la gem "safe" (DPS pur) mais pas la seule viable
- [ ] Aucune gem ne doit valoir > 200 gold à Tier 1 (brise l'économie)
