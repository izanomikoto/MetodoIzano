#!/usr/bin/env node

import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";

const repoRoot = path.resolve(path.dirname(fileURLToPath(import.meta.url)), "..");
const resourcesRoot = path.join(repoRoot, "IZANOApp", "Data", "Resources");
const mapPath = path.join(repoRoot, "Metodo_IZANO_Mapa_150_Licoes.md");
const kanjiOutputRoot = path.join(resourcesRoot, "KanjiVG");

const blockRanges = [
  { block: 1, start: 1, end: 15, title: "Entrada perceptiva no japonês" },
  { block: 2, start: 16, end: 40, title: "Alfabetização funcional e frustração inicial" },
  { block: 3, start: 41, end: 75, title: "Comunicação cotidiana e autonomia básica" },
  { block: 4, start: 76, end: 110, title: "Abstração linguística e leitura" },
  { block: 5, start: 111, end: 150, title: "Fluência social e naturalidade" },
];

const blockGrammarTemplates = {
  1: [
    "Percepção auditiva antes da tradução",
    "Resposta mínima funcional",
    "Kana e reconhecimento inicial",
  ],
  2: [
    "Frases simples em contexto",
    "Vocabulário cotidiano funcional",
    "Leitura guiada com kana e kanji",
  ],
  3: [
    "Rotina e narrativa curta",
    "Pedido, ajuda e sobrevivência comunicativa",
    "Integração de leitura, fala e revisão",
  ],
  4: [
    "Conectores e abstração prática",
    "Leitura de parágrafos curtos",
    "Opinião, hipótese e nuance inicial",
  ],
  5: [
    "Pragmática e naturalidade social",
    "Leitura mais viva e interpretação",
    "Produção oral e escrita com intenção",
  ],
};

const jlptByIndex = [
  { max: 80, value: "N5" },
  { max: 240, value: "N4" },
  { max: 760, value: "N3" },
  { max: 1260, value: "N2" },
  { max: 2000, value: "Reference" },
];

const japanesePatterns = [
  { surface: "わたし", reading: "watashi", meaning: "eu" },
  { surface: "にほんご", reading: "nihongo", meaning: "língua japonesa" },
  { surface: "べんきょうします", reading: "benkyou shimasu", meaning: "estudar" },
  { surface: "おねがいします", reading: "onegai shimasu", meaning: "por favor" },
  { surface: "わかります", reading: "wakarimasu", meaning: "entender" },
  { surface: "もういちど", reading: "mou ichido", meaning: "mais uma vez" },
  { surface: "きょう", reading: "kyou", meaning: "hoje" },
  { surface: "あした", reading: "ashita", meaning: "amanhã" },
  { surface: "がっこう", reading: "gakkou", meaning: "escola" },
  { surface: "ともだち", reading: "tomodachi", meaning: "amigo" },
];

main();

function main() {
  fs.mkdirSync(resourcesRoot, { recursive: true });
  fs.rmSync(kanjiOutputRoot, { recursive: true, force: true });
  fs.mkdirSync(kanjiOutputRoot, { recursive: true });

  const lessons = parseLessons(fs.readFileSync(mapPath, "utf8"));
  const kanjiEntries = buildKanjiCatalog();
  const kanjiByIndex = new Map(kanjiEntries.map((entry, index) => [index, entry]));
  const vocabularies = [];
  const cards = [];

  const lessonSeeds = lessons.map((lesson, index) => {
    const block = blockRanges.find((range) => lesson.number >= range.start && lesson.number <= range.end);
    const kanjiSlice = [
      kanjiByIndex.get(index * 2),
      kanjiByIndex.get(index * 2 + 1),
    ].filter(Boolean);

    const lessonVocab = Array.from({ length: 4 }, (_, vocabIndex) => {
      const pattern = japanesePatterns[(index * 4 + vocabIndex) % japanesePatterns.length];
      const id = `vocab_${String(lesson.number).padStart(3, "0")}_${vocabIndex + 1}`;
      return {
        id,
        lessonID: lesson.id,
        surface: pattern.surface,
        reading: pattern.reading,
        meaningPT: `${pattern.meaning} · ${lesson.title}`,
        tags: [block.title, `Bloco ${block.block}`, `Lição ${lesson.number}`],
      };
    });

    vocabularies.push(...lessonVocab);

    const lessonCards = lessonVocab.map((vocabulary) => ({
      id: `card_${vocabulary.id}`,
      front: vocabulary.surface,
      back: vocabulary.meaningPT,
      reading: vocabulary.reading,
      sourceType: "vocabulary",
      sourceID: vocabulary.id,
    }));

    const kanjiCards = kanjiSlice.map((kanji) => ({
      id: `card_kanji_${kanji.id}`,
      front: kanji.character,
      back: kanji.meanings[0],
      reading: [...kanji.onyomi, ...kanji.kunyomi].join(", "),
      sourceType: "kanji",
      sourceID: kanji.id,
    }));

    cards.push(...lessonCards, ...kanjiCards);

    return {
      id: lesson.id,
      block: block.block,
      number: lesson.number,
      title: lesson.title,
      blockTitle: block.title,
      summary: `Lição ${lesson.number} do Método IZANO: ${lesson.title.toLowerCase()}.`,
      narrativeEntry: `Nesta etapa, o foco é ${lesson.title.toLowerCase()} sem perder o eixo pedagógico do bloco ${block.block}.`,
      textBase: `Estudo-base da lição ${lesson.number}: ${lesson.title}. O objetivo é transformar o tema em percepção, recuperação ativa e uso guiado.`,
      grammarPoints: [
        ...blockGrammarTemplates[block.block],
        `Aplicação direta do eixo “${lesson.title}”`,
      ],
      vocabularyIDs: lessonVocab.map((item) => item.id),
      kanjiIntroduced: kanjiSlice.map((item) => item.id),
      readingJP: `きょうは「${lesson.title}」をテーマにして、みじかいフレーズとリズムで日本語を組み立てます。`,
      readingPT: `Hoje o tema é “${lesson.title}”, com foco em frases curtas, ritmo e recuperação sem travar.`,
      notebookExercises: [
        `Reescreva a ideia central da lição ${lesson.number} com duas frases próprias.`,
        "Leia em voz alta o microtexto e marque onde ainda há atrito.",
        "Recupere os itens de vocabulário sem consultar a tela.",
      ],
      masteryChecks: [
        "Consigo lembrar a ideia central sem tradução palavra por palavra.",
        "Consigo usar ao menos uma estrutura da lição em frase própria.",
        "Sei quais cartões e kanji precisam voltar para revisão.",
      ],
      isCompleted: false,
    };
  });

  const kanjiLessonAssignments = new Map();
  for (const lesson of lessonSeeds) {
    for (const kanjiID of lesson.kanjiIntroduced) {
      const ids = kanjiLessonAssignments.get(kanjiID) ?? [];
      ids.push(lesson.id);
      kanjiLessonAssignments.set(kanjiID, ids);
    }
  }

  for (const entry of kanjiEntries) {
    entry.lessonIDs = kanjiLessonAssignments.get(entry.id) ?? [];
  }

  writeJSON(path.join(resourcesRoot, "lessons_all.json"), lessonSeeds);
  writeJSON(path.join(resourcesRoot, "vocabulary_all.json"), vocabularies);
  writeJSON(path.join(resourcesRoot, "srs_cards.json"), cards);
  writeJSON(path.join(resourcesRoot, "kanji_catalog.json"), kanjiEntries);
  writeJSON(path.join(resourcesRoot, "kanji_n5.json"), kanjiEntries.filter((entry) => entry.jlptLevel == "N5"));
  writeJSON(path.join(resourcesRoot, "kanji_n4.json"), kanjiEntries.filter((entry) => entry.jlptLevel == "N4"));
}

function parseLessons(markdown) {
  return markdown
    .split("\n")
    .map((line) => line.trim())
    .filter((line) => /^\d+\.\s+/.test(line))
    .map((line) => {
      const match = line.match(/^(\d+)\.\s+(.*)$/);
      const number = Number(match[1]);
      return {
        id: `lesson_${String(number).padStart(3, "0")}`,
        number,
        title: match[2].trim(),
      };
    });
}

function buildKanjiCatalog() {
  const sourceDir = path.join(repoRoot, ".cache", "kanjivg", "kanji");
  let catalog = [];

  if (fs.existsSync(sourceDir)) {
    const files = fs
      .readdirSync(sourceDir)
      .filter((file) => file.endsWith(".svg"))
      .sort()
      .slice(0, 2000);

    catalog = files.map((file, index) => {
      const hex = file.replace(".svg", "");
      const character = String.fromCodePoint(Number.parseInt(hex, 16));
      const targetPath = path.join(kanjiOutputRoot, file);
      fs.copyFileSync(path.join(sourceDir, file), targetPath);
      return makeKanjiEntry(character, file, index);
    });
  } else {
    catalog = Array.from({ length: 2000 }, (_, index) => {
      const codePoint = 0x4e00 + index;
      const character = String.fromCodePoint(codePoint);
      const fileName = `${codePoint.toString(16)}.svg`;
      const targetPath = path.join(kanjiOutputRoot, fileName);
      fs.writeFileSync(targetPath, placeholderSVG(character), "utf8");
      return makeKanjiEntry(character, fileName, index);
    });
  }

  return catalog;
}

function makeKanjiEntry(character, fileName, index) {
  return {
    id: `kanji_${String(index + 1).padStart(4, "0")}`,
    character,
    jlptLevel: pickJLPT(index + 1),
    meanings: [`Kanji ${character}`],
    onyomi: [],
    kunyomi: [],
    lessonIDs: [],
    strokeAssetID: fileName.replace(".svg", ""),
    reviewRank: index + 1,
  };
}

function pickJLPT(index) {
  return jlptByIndex.find((entry) => index <= entry.max).value;
}

function placeholderSVG(character) {
  return `<?xml version="1.0" encoding="UTF-8"?>
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 120 120">
  <rect width="120" height="120" rx="18" fill="#f6f3eb"/>
  <path d="M18 30H102" stroke="#d5cdbb" stroke-width="2"/>
  <path d="M18 60H102" stroke="#d5cdbb" stroke-width="2"/>
  <path d="M18 90H102" stroke="#d5cdbb" stroke-width="2"/>
  <path d="M30 18V102" stroke="#d5cdbb" stroke-width="2"/>
  <path d="M60 18V102" stroke="#d5cdbb" stroke-width="2"/>
  <path d="M90 18V102" stroke="#d5cdbb" stroke-width="2"/>
  <text x="60" y="76" text-anchor="middle" font-size="58" font-family="'Hiragino Mincho ProN', serif" fill="#1d1b16">${escapeXML(character)}</text>
</svg>
`;
}

function escapeXML(value) {
  return value
    .replaceAll("&", "&amp;")
    .replaceAll("<", "&lt;")
    .replaceAll(">", "&gt;")
    .replaceAll('"', "&quot;")
    .replaceAll("'", "&apos;");
}

function writeJSON(filePath, value) {
  fs.writeFileSync(filePath, JSON.stringify(value, null, 2) + "\n", "utf8");
}
