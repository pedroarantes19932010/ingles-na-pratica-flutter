// Development plugin. Generates an editable, clickable prototype in the current Figma file.
const ink = { r: 0.08, g: 0.17, b: 0.16 };
const green = { r: 0.09, g: 0.39, b: 0.36 };
const paper = { r: 0.96, g: 0.98, b: 0.96 };
const white = { r: 1, g: 1, b: 1 };
const regular = { family: "Inter", style: "Regular" };
const bold = { family: "Inter", style: "Bold" };
const fill = color => [{ type: "SOLID", color }];

function text(parent, value, size, font, color, width) {
  const node = figma.createText();
  parent.appendChild(node);
  node.fontName = font;
  node.fontSize = size;
  node.characters = value;
  node.fills = fill(color);
  node.resize(width, node.height);
  node.textAutoResize = "HEIGHT";
}
function block(parent, label, primary) {
  const frame = figma.createFrame();
  frame.name = label;
  frame.layoutMode = "VERTICAL";
  frame.paddingTop = frame.paddingBottom = 14;
  frame.paddingLeft = frame.paddingRight = 16;
  frame.cornerRadius = 14;
  frame.resize(342, 50);
  frame.counterAxisSizingMode = "FIXED";
  frame.fills = fill(primary ? green : white);
  text(frame, label, 16, primary ? bold : regular, primary ? white : ink, 310);
  parent.appendChild(frame);
  return frame;
}

async function build() {
  await Promise.all([figma.loadFontAsync(regular), figma.loadFontAsync(bold)]);
  const question = "Podemos remarcar para quarta-feira?";
  const correct = "Could we reschedule for Wednesday?";
  const incorrect = "Could we cancel on Wednesday?";
  const screens = [
    ["Início", "Inglês na Prática", "Seu progresso\n0 acertos em 0 tentativas", [
      ["Remarcar uma aula", true, "Questão"], ["Atender um passageiro", false],
      ["Apresentar-se numa entrevista", false], ["Revisar erros (0)", false],
    ]],
    ["Questão", "Remarcar uma aula", question, [
      [correct, false], [incorrect, false, "Resposta selecionada"], ["Is our class today?", false],
    ]],
    ["Resposta selecionada", "Remarcar uma aula", question, [
      [correct, false], [incorrect, true], ["Is our class today?", false],
      ["Conferir", true, "Correção"],
    ]],
    ["Correção", "Remarcar uma aula", "Resposta correta: " + correct +
      "\n\nReschedule significa remarcar.", [["Voltar ao início", true, "Início com erro"]]],
    ["Início com erro", "Inglês na Prática", "Seu progresso\n0 acertos em 1 tentativa", [
      ["Revisar erros (1)", true, "Revisão"], ["Remarcar uma aula", false],
    ]],
    ["Revisão", "Revisão", question, [
      [correct, false, "Revisão selecionada"], [incorrect, false], ["Is our class today?", false],
    ]],
    ["Revisão selecionada", "Revisão", question, [
      [correct, true], [incorrect, false], ["Is our class today?", false],
      ["Conferir", true, "Revisão concluída"],
    ]],
    ["Revisão concluída", "Revisão", "Sessão concluída\n1 de 1 corretas", [
      ["Voltar ao início", true, "Início após revisão"],
    ]],
    ["Início após revisão", "Inglês na Prática", "Seu progresso\n1 acerto em 2 tentativas", [
      ["Revisar erros (0)", false], ["Reiniciar demonstração", true, "Início"],
    ]],
  ];
  const links = [];
  const bounds = figma.viewport.bounds;
  const frames = screens.map(([name, title, prompt, blocks], index) => {
    const frame = figma.createFrame();
    frame.name = name;
    frame.layoutMode = "VERTICAL";
    frame.resize(390, 800);
    frame.primaryAxisSizingMode = frame.counterAxisSizingMode = "FIXED";
    frame.paddingLeft = frame.paddingRight = 24;
    frame.paddingTop = frame.paddingBottom = 32;
    frame.itemSpacing = 18;
    frame.fills = fill(paper);
    frame.x = bounds.x + (index % 3) * 424;
    frame.y = bounds.y + Math.floor(index / 3) * 834;
    text(frame, title, 23, bold, ink, 342);
    text(frame, prompt, 17, regular, ink, 342);
    for (const [label, primary, target] of blocks) {
      const button = block(frame, label, primary);
      if (target) links.push({button, target});
    }
    return frame;
  });
  const byName = new Map(frames.map(frame => [frame.name, frame]));
  for (const {button, target} of links) {
    await button.setReactionsAsync([{
      trigger: {type: "ON_CLICK"},
      actions: [{
        type: "NODE",
        destinationId: byName.get(target).id,
        navigation: "NAVIGATE",
        transition: null,
        preserveScrollPosition: false,
      }],
    }]);
  }
  figma.currentPage.selection = [frames[0]];
  figma.viewport.scrollAndZoomIntoView(frames);
}
build().then(() => figma.closePlugin("Protótipo navegável criado."))
  .catch(error => figma.closePlugin(String(error)));
