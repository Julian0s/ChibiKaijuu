# 📐 ESPECIFICAÇÃO COMPLETA DOS SPRITES - ChibiKaijuu

> **Guia completo para criação de assets visuais do jogo ChibiKaijuu**

## 🎯 FORMATO E ESPECIFICAÇÕES TÉCNICAS

### Formato dos Arquivos
- **Tipo:** PNG com transparência (alpha channel)
- **Resolução:** 160x160 pixels (baseado em `GameConfig.kaijuuSize = 160`)
- **Profundidade:** 32-bit RGBA
- **Fundo:** Transparente
- **Estilo:** Pixel art ou cartoon 2D

### Nomenclatura dos Arquivos
```
[estágio]_kaijuu_[animação]_[frame].png
```

**Exemplos:**
- `baby_kaijuu_idle_0000.png`
- `baby_kaijuu_idle_0001.png`
- `baby_kaijuu_happy_0000.png`
- `juvenile_kaijuu_eating_0003.png`

---

## 🐾 SPRITES DO KAIJUU - DETALHAMENTO COMPLETO

### ESTÁGIOS DE EVOLUÇÃO (5 estágios)

#### 1. **Baby** (Inicial)
- **Tamanho:** Pequeno, fofo, cabeça grande
- **Cores:** Verde claro (`#66D27A`) como base
- **Características:** Olhos grandes, chifres pequenos, barriguinha (`#F2F7D8`)

#### 2. **Juvenile**
- **Tamanho:** 20% maior que baby
- **Desenvolvimento:** Chifres mais definidos, corpo mais proporcional

#### 3. **Adult**
- **Tamanho:** 40% maior que baby
- **Características:** Totalmente desenvolvido, cores mais vibrantes

#### 4. **Rare**
- **Tamanho:** 60% maior que baby
- **Especial:** Aura brilhante, cores iridescentes, detalhes dourados

#### 5. **Legendary**
- **Tamanho:** 80% maior que baby
- **Épico:** Efeitos mágicos, aura rainbow, cristais no corpo

### ANIMAÇÕES POR ESTÁGIO

> **Para CADA estágio (5x), precisa de:**

#### 1. **IDLE** (Parado) - 8 frames
- **Duração:** 120ms por frame (`GameConfig.idleAnimationMs`)
- **Animação:** Respiração suave, piscar ocasional, balanço leve
- **Loop:** Contínuo

#### 2. **HAPPY** (Feliz) - 6 frames
- **Duração:** 80ms por frame
- **Animação:** Pulos pequenos, brilho nos olhos, sorriso
- **Trigger:** Quando mood > 80 ou após interação positiva

#### 3. **SAD** (Triste) - 6 frames
- **Duração:** 80ms por frame
- **Animação:** Cabeça baixa, lágrimas, movimento lento
- **Trigger:** Quando mood < 30

#### 4. **SLEEPING** (Dormindo) - 8 frames
- **Duração:** 120ms por frame
- **Animação:** Posição deitada, "Z" flutuando, respiração lenta
- **Estado:** Quando `isSleeping = true`

#### 5. **EATING** (Comendo) - 10 frames
- **Duração:** 80ms por frame
- **Animação:** Mastigação, food particles, barriga crescendo
- **Trigger:** Durante `FeedAction`

#### 6. **PLAYING** (Brincando) - 10 frames
- **Duração:** 80ms por frame
- **Animação:** Movimento energético, bolhas, diversão
- **Trigger:** Durante `PlayAction`

#### 7. **BATHING** (Tomando banho) - 10 frames
- **Duração:** 80ms por frame
- **Animação:** Sabão, brilho de limpeza, respingos d'água
- **Trigger:** Durante `BathAction`

#### 8. **IRRITATED** (Irritado) - 6 frames
- **Duração:** 80ms por frame
- **Animação:** Steam saindo da cabeça, cores avermelhadas
- **Trigger:** Quando mood muito baixo antes do escape

#### 9. **EVOLVING** (Evoluindo) - 12 frames
- **Duração:** 70ms por frame
- **Animação:** Brilho intenso, transformação, particles mágicas
- **Estado:** Durante processo de evolução

---

## 🏞️ SPRITES DO CENÁRIO

### PLATAFORMA (Platform)
- **Arquivo:** `platform.png`
- **Tamanho:** 320x100 pixels (`GameConfig.platformWidth` x `platformHeight`)
- **Estilo:** Pedra natural ou madeira, textura orgânica
- **Detalhes:** Bordas irregulares, pequenas plantas/musgos

### SOMBRA (Shadow)
- **Arquivo:** `shadow.png`
- **Tamanho:** 120x40 pixels (`GameConfig.shadowWidth` x `shadowHeight`)
- **Estilo:** Oval difusa, semi-transparente
- **Cor:** Preto com 30% de opacidade, blur aplicado

### BACKGROUND LAYERS (Parallax)

#### 1. **Sky Layer**
- **Arquivo:** `sky.png`
- **Tamanho:** 720x640 pixels (2x screen width para parallax)
- **Conteúdo:** Céu gradiente, nuvens estáticas

#### 2. **Clouds Layer**
- **Arquivo:** `clouds.png`
- **Tamanho:** 1080x640 pixels (3x screen width)
- **Conteúdo:** Nuvens separadas, movimento lento

#### 3. **Hills Layer**
- **Arquivo:** `hills.png`
- **Tamanho:** 540x640 pixels (1.5x screen width)
- **Conteúdo:** Montanhas distantes, silhuetas

#### 4. **Trees Layer**
- **Arquivo:** `trees.png`
- **Tamanho:** 360x640 pixels (1x screen width)
- **Conteúdo:** Árvores próximas, detalhes de folhagem

---

## ✨ EFEITOS VISUAIS

### Partículas de Felicidade
- **Arquivos:** `particle_heart_01.png` até `particle_heart_05.png`
- **Tamanho:** 16x16 pixels cada
- **Uso:** Quando Kaijuu está muito feliz

### Bolhas de Brincadeira
- **Arquivos:** `bubble_01.png` até `bubble_08.png`
- **Tamanho:** 24x24 pixels cada
- **Uso:** Durante ação de Play

### Sparkles de Limpeza
- **Arquivos:** `sparkle_01.png` até `sparkle_06.png`
- **Tamanho:** 20x20 pixels cada
- **Uso:** Durante ação de Bath

---

## 📊 RESUMO QUANTITATIVO

### Total de Sprites Necessários

#### **KAIJUU** (por estágio): 76 frames x 5 estágios = **380 sprites**
| Animação | Frames | Duração (ms) |
|----------|--------|--------------|
| Idle | 8 | 120 |
| Happy | 6 | 80 |
| Sad | 6 | 80 |
| Sleeping | 8 | 120 |
| Eating | 10 | 80 |
| Playing | 10 | 80 |
| Bathing | 10 | 80 |
| Irritated | 6 | 80 |
| Evolving | 12 | 70 |
| **Subtotal por estágio** | **76 frames** | - |

#### **CENÁRIO:** **7 sprites**
- Platform: 1
- Shadow: 1
- Sky: 1
- Clouds: 1
- Hills: 1
- Trees: 1
- Background decorativo: 1

#### **EFEITOS:** **19 sprites**
- Particles: 5
- Bubbles: 8
- Sparkles: 6

### **🎯 TOTAL GERAL: 406 sprites**

---

## 🎨 PALETA DE CORES OFICIAL

```css
/* Kaijuu Principal */
--skin-color: #66D27A;
--skin-shadow: #46B25E;
--belly-color: #F2F7D8;
--horn-color: #FFD45E;
--cheeks-color: #FF9EB3;
--eyes-color: #1C1C1C;
--eyes-highlight: #FFFFFF;

/* UI Colors */
--coin-color: #FFD700;
--health-bar: #E74C3C;
--energy-bar: #3498DB;
--mood-good: #2ECC71;
--mood-bad: #E74C3C;
```

---

## 📁 ESTRUTURA DE PASTAS

```
assets/
└── sprites/
    ├── kaijuu/
    │   ├── baby/
    │   │   ├── baby_kaijuu_idle_0000.png
    │   │   ├── baby_kaijuu_idle_0001.png
    │   │   ├── ...
    │   │   ├── baby_kaijuu_happy_0000.png
    │   │   └── ... (76 arquivos)
    │   ├── juvenile/ (76 arquivos)
    │   ├── adult/ (76 arquivos)
    │   ├── rare/ (76 arquivos)
    │   └── legendary/ (76 arquivos)
    ├── env/
    │   ├── platform.png
    │   ├── shadow.png
    │   └── backgrounds/
    │       ├── sky.png
    │       ├── clouds.png
    │       ├── hills.png
    │       └── trees.png
    └── effects/
        ├── particles/
        │   ├── particle_heart_01.png
        │   └── ... (5 arquivos)
        ├── bubbles/
        │   ├── bubble_01.png
        │   └── ... (8 arquivos)
        └── sparkles/
            ├── sparkle_01.png
            └── ... (6 arquivos)
```

---

## 🚀 PRIORIDADE DE DESENVOLVIMENTO

### **FASE 1 - MVP Visual (Essencial)**
1. **Baby Stage completo** (76 sprites)
2. **Cenário básico** (Platform + Shadow + Sky)
3. **Efeitos básicos** (Particles de felicidade)

### **FASE 2 - Evolução Completa**
4. **Demais estágios** (Juvenile, Adult, Rare, Legendary)
5. **Background completo** (Todos os layers de parallax)

### **FASE 3 - Polish**
6. **Todos os efeitos visuais** (Bubbles, Sparkles)
7. **Refinamentos e otimizações**

---

## 📝 NOTAS TÉCNICAS

- **Performance:** Sprites são carregados sob demanda por estágio
- **Memory:** Usar compressão PNG otimizada para web
- **Animações:** Sistema de sprite sheets pode ser considerado para otimização futura
- **Scalability:** Todos os tamanhos são baseados em `GameConfig` para fácil ajuste

---

**Esta especificação serve como guia completo para criar todos os assets visuais necessários para o ChibiKaijuu!** 🎨✨

*Última atualização: Setembro 2025*