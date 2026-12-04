// Development plugin. Generates four editable frames in the current Figma file.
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
}

async function build() {
  await Promise.all([figma.loadFontAsync(regular), figma.loadFontAsync(bold)]);
  const screens = [
    ["Início", "Inglês na Prática", "Seu progresso\n0 acertos em 0 tentativas", [
      ["Remarcar uma aula", false], ["Atender um passageiro", false],
      ["Apresentar-se numa entrevista", false], ["Revisar erros (0)", false],
    ]],
    ["Questão", "Remarcar uma aula", "Podemos remarcar para quarta-feira?", [
      ["Could we reschedule for Wednesday?", false],
      ["Could we cancel on Wednesday?", false], ["Is our class today?", false],
      ["Conferir", true],
    ]],
    ["Correção", "Remarcar uma aula", "Could we reschedule for Wednesday?\n\nReschedule significa remarcar.", [
      ["Ouvir em inglês", false], ["Continuar", true],
    ]],
    ["Revisão", "Revisão", "Sessão concluída\n1 de 1 corretas", [["Voltar ao início", true]]],
  ];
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
    frame.x = bounds.x + index * 424;
    frame.y = bounds.y;
    text(frame, title, 23, bold, ink, 342);
    text(frame, prompt, 17, regular, ink, 342);
    blocks.forEach(([label, primary]) => block(frame, label, primary));
    return frame;
  });
  figma.currentPage.selection = frames;
  figma.viewport.scrollAndZoomIntoView(frames);
}
build().then(() => figma.closePlugin("Quatro telas criadas."))
  .catch(error => figma.closePlugin(String(error)));
