# Archer — Poses à générer dans ComfyUI

> **Méthode** : Garde le **même seed** (ex: `42`) pour toutes les poses → personnage identique.
> Seule la partie **[POSE]** change à la fin du prompt positif.
> IPAdapter sur `archer_ref_final.png` force la cohérence du design.

---

## Prompt base (commun à toutes les poses)

```
PixelArtRedmond, pixel art dark fantasy female archer, red hooded cloak flowing cape,
long brown hair, dark leather armor corset with buckles,
(glowing magical fire bow:1.5) flaming red orange aura burning ember glow,
fire arrow nocked, (full body:1.4), (entire character visible:1.4),
transparent background, (masterpiece:1.2), (best quality:1.1),
game sprite, thick dark outline, high detail, gothic dark fantasy, warm red palette,
[POSE]
```

---

## Poses — remplace [POSE] par chaque ligne

| # | Nom | [POSE] à coller | Seed |
|---|-----|----------------|------|
| 1 | **Idle** | `IDLE POSE standing upright bow at side arms relaxed facing right` | 42 |
| 2 | **Walk** | `WALKING POSE mid stride left foot forward leaning slightly facing right` | 42 |
| 3 | **Shoot** | `SHOOTING POSE drawing bow fully pulled back aiming right fire arrow ready to release` | 42 |
| 4 | **Hit** | `HIT POSE recoiling backwards stumbling arms raised pain expression` | 42 |
| 5 | **Death** | `DEATH POSE collapsing falling to ground knees buckling body going limp` | 42 |
| 6 | **Idle — Left** | `IDLE POSE standing upright bow at side arms relaxed facing left mirrored` | 42 |
| 7 | **Walk — Left** | `WALKING POSE mid stride facing left mirrored` | 42 |
| 8 | **Shoot — Left** | `SHOOTING POSE drawing bow aiming left fire arrow ready` | 42 |
| 9 | **Idle — Back** | `IDLE POSE standing seen from behind back facing viewer bow visible at side` | 42 |
| 10 | **Walk — Back** | `WALKING POSE seen from behind back to viewer striding forward` | 42 |

---

## Paramètres KSampler recommandés

```
Seed:      42 (fixé — NE PAS mettre random)
Steps:     30
CFG:       7.0
Sampler:   dpmpp_2m
Scheduler: karras
Denoise:   1.0
```

---

## Ordre de travail conseillé

1. Génère d'abord **Idle** → valide que le design est fidèle à la référence
2. Ajuste IPAdapter strength (0.4–0.6) jusqu'à satisfaction
3. Génère toutes les poses avec ce même réglage
4. Les vues "back" et "left" sont optionnelles si tu utilises flip en Godot

---

## Astuce : flip horizontal en Godot

Pour les poses "gauche", inutile de toutes générer.
Dans Godot, sur le sprite : `flip_h = true` → même sprite, direction inversée.
Gain de temps x2.
