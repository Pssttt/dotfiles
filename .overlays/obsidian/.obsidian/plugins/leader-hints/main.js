const {Plugin} = require("obsidian");

const DELAY_MS = 120;
const groups = {f:"Find", n:"Notes", y:"Yank", m:"Markdown", b:"Tabs", i:"Insert"};
const labels = {
  "workspace:copy-url":"Copy Obsidian URL", "workspace:copy-full-path":"Copy full path",
  "switcher:open":"Find note", "global-search:open":"Search vault",
  "app:toggle-left-sidebar":"Toggle sidebar", "file-explorer:new-file":"New note",
  "insert-template":"Insert template", "markdown:toggle-preview":"Reading view",
  "workspace:close":"Close tab", "editor:toggle-comments":"Toggle comment"
};

function parse(text) {
  const aliases = new Map(), maps = new Map();
  for (const line of text.split(/\r?\n/)) {
    const [op, key, ...args] = line.trim().split(/\s+/);
    if (op === "exmap" && args[0] === "obcommand") aliases.set(key,args[1]);
    if (key && /^(?:nmap|nnoremap|map)$/.test(op)) maps.set(key,args.join(" "));
  }
  const leader = maps.get("<Space>") || "<Space>";
  const entries = new Map();
  for (const [key, rhs] of maps) {
    if (!key.startsWith(leader) || key === leader) continue;
    const ex = rhs.replace(/^:/,"").replace(/<CR>$/i,"").replace(/<space>/gi," ");
    const id = aliases.get(ex) || ex.replace(/^obcommand /,"");
    entries.set(key.slice(leader.length), id);
  }
  return {leader, entries};
}

module.exports = class LeaderHints extends Plugin {
  async onload() {
    this.path = this.app.plugins.plugins["obsidian-vimrc-support"]?.settings.vimrcFileName || ".obsidian.vimrc";
    await this.refresh();
    this.registerEvent(this.app.vault.on("raw", path => {
      if (path === this.path) this.refresh();
    }));
    this.registerEvent(this.app.workspace.on("active-leaf-change",()=>this.hide()));
    this.registerDomEvent(document,"keydown",e=>this.key(e),true);
    for (const event of ["pointerdown","focusout","compositionstart"])
      this.registerDomEvent(document,event,()=>this.hide(),true);
    this.registerDomEvent(window,"blur",()=>this.hide());
  }
  async refresh() {
    try { this.config = parse(await this.app.vault.adapter.read(this.path)); }
    catch { this.config = parse(""); }
    this.hide();
  }
  onunload() { this.hide(); }
  hide() {
    clearTimeout(this.timer);
    this.timer = null;
    this.popup?.remove();
    this.popup = null;
    this.editor = null;
  }
  key(e) {
    if (["Shift","Control","Alt","Meta"].includes(e.key)) return;
    if (e.key === "Escape" || e.isComposing) return this.hide();
    if (!this.editor && (e.key !== " " || e.ctrlKey || e.altKey || e.metaKey || e.shiftKey)) return;
    const editor = this.app.workspace.activeEditor?.editor?.cm;
    if (!editor?.contentDOM?.contains(e.target)) return this.hide();
    this.editor = editor;
    // Observe Vim's pending keys after it handles the event. Never consume a key.
    setTimeout(() => {
      if (this.editor !== editor) return;
      if (!this.pending()) return this.hide();
      if (this.popup) this.draw();
      else if (!this.timer) this.timer = setTimeout(()=>this.draw(), DELAY_MS);
    });
  }
  pending() {
    const vim = this.editor?.cm?.state?.vim;
    if (!vim || vim.insertMode || vim.visualMode || vim.inputState?.operator) return null;
    const keys = vim.inputState?.keyBuffer?.join("") || "";
    const {leader,entries} = this.config;
    if (!keys.startsWith(leader)) return null;
    const prefix = keys.slice(leader.length), items = new Map();
    for (const [seq,id] of entries) {
      if (!seq.startsWith(prefix) || seq === prefix) continue;
      const rest = seq.slice(prefix.length);
      const next = rest.match(/^<[^>]+>|^./u)[0];
      const branch = rest !== next;
      const name = branch ? groups[prefix+next] || "More" :
        labels[id] || this.app.commands.commands[id]?.name || id;
      items.set(next,{name,branch});
    }
    return items.size ? {prefix,items} : null;
  }
  draw() {
    const state = this.pending();
    if (!state) return this.hide();
    const {prefix,items} = state;
    const box = this.popup ||= document.body.createDiv({cls:"leader-hints"});
    box.empty();
    box.toggleClass("lh-compact",items.size <= 3);
    const head = box.createDiv({cls:"lh-head"});
    head.createSpan({text:groups[prefix] || "Leader"});
    head.createSpan({text:["Space",...prefix].join("  "),cls:"lh-trail"});
    const grid = box.createDiv({cls:"lh-grid"});
    for (const [key,{name,branch}] of items) {
      const row = grid.createDiv({cls:"lh-row"});
      row.createEl("kbd",{text:key});
      row.createSpan({text:name});
      if (branch) row.createSpan({text:"›",cls:"lh-arrow"});
    }
  }
};
