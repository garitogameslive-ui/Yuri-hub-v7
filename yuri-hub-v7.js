const REPO_OWNER = "garitogameslive-ui";
const REPO_NAME = "Yuri-Hub-v7";
const BRANCH = "main";
const RAW_BASE = `https://raw.githubusercontent.com/${REPO_OWNER}/${REPO_NAME}/${BRANCH}/`;

const REPO_FILES = [
  {
    path: "src/LoadingScreenYuriHubV7.lua",
    tag: "Loader",
    desc: "Intro 'made by' -> 'giselecorreglian', tela de loading e chamada do yurihubv7.lua.",
    code: `local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local ICON_ASSET_ID = "rbxassetid://81069588413317"
local HUB_URL = "${RAW_BASE}src/yurihubv7.lua"
local LOAD_DURATION = 2.0
print("[YuriHubV7] Loader pronto:", HUB_URL)`
  },
  {
    path: "src/anim/R6Headbop.lua",
    tag: "Anim R6",
    desc: "Animação Headbop em R6 restaurando o Neck.C0 ao desligar.",
    code: `local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local M = {}
function M.createController(opts)
	local speed = (opts and opts.speed) or 7.5
	local amp = math.rad((opts and opts.angle) or 18)
	local player = Players.LocalPlayer
	local active, conn, origC0, neckRef = false, nil, nil, nil
	local function stop()
		active = false
		if conn then conn:Disconnect(); conn = nil end
		if neckRef and neckRef.Parent and origC0 then neckRef.C0 = origC0 end
		neckRef, origC0 = nil, nil
	end
	return {
		setEnabled = function(on)
			if not on then stop(); return true end
			stop()
			local neck = player.Character and player.Character:FindFirstChild("Torso") and player.Character.Torso:FindFirstChild("Neck")
			if not neck then return false end
			neckRef, origC0, active = neck, neck.C0, true
			local t = 0
			conn = RunService.RenderStepped:Connect(function(dt)
				if not active or not neckRef or not neckRef.Parent then stop(); return end
				t += dt * speed
				neckRef.C0 = origC0 * CFrame.Angles(math.sin(t) * amp, 0, math.cos(t * 0.5) * (amp * 0.25))
			end)
			return true
		end,
		destroy = stop,
	}
end
return M`
  },
  {
    path: "src/anim/R6TweenSlop.lua",
    tag: "Anim R6",
    desc: "Animação procedural R6 em joints do Torso com retorno suave.",
    code: `local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local M = {}
function M.createController(opts)
	local speed = (opts and opts.speed) or 5.0
	local player = Players.LocalPlayer
	local active, conn, joints = false, nil, {}
	local function stop()
		active = false
		if conn then conn:Disconnect(); conn = nil end
		for _, d in pairs(joints) do if d.joint and d.joint.Parent then d.joint.C0 = d.base end end
		joints = {}
	end
	return {
		setEnabled = function(on)
			if not on then stop(); return true end
			stop()
			local torso = player.Character and player.Character:FindFirstChild("Torso")
			if not torso then return false end
			for _, name in ipairs({ "Neck", "Right Shoulder", "Left Shoulder", "Right Hip", "Left Hip" }) do
				local j = torso:FindFirstChild(name)
				if j then joints[name] = { joint = j, base = j.C0 } end
			end
			active = true; local t = 0
			conn = RunService.RenderStepped:Connect(function(dt)
				if not active then stop(); return end
				t += dt * speed
				if joints["Neck"] then joints["Neck"].joint.C0 = joints["Neck"].base * CFrame.Angles(math.rad(10 * math.sin(t)), math.rad(12 * math.cos(t)), 0) end
			end)
			return true
		end,
		destroy = stop,
	}
end
return M`
  },
  {
    path: "src/anim/R6CartoonFall.lua",
    tag: "Anim R6",
    desc: "Plataforma invisível 2048x0.8x2048 para andar no ar + animação e /e wave.",
    code: `-- Módulo R6CartoonFall.lua (use o código completo salvo no chat)`
  },
  {
    path: "src/tools/AutoPiano.lua",
    tag: "Tool",
    desc: "Auto Piano com presets e controle de BPM.",
    code: `-- Módulo AutoPiano.lua (use o código completo salvo no chat)`
  },
  {
    path: "src/games/mm2.lua",
    tag: "Game",
    desc: "Murder Mystery 2: Auto Farm Coins, TP GunDrop e TP Lobby.",
    code: `-- Módulo mm2.lua (use o código completo salvo no chat)`
  },
  {
    path: "src/games/ftap.lua",
    tag: "Game",
    desc: "Fling Things and People: Dash, Super Jump e Reset.",
    code: `-- Módulo ftap.lua (use o código completo salvo no chat)`
  },
  {
    path: "src/games/bladeball.lua",
    tag: "Game",
    desc: "Blade Ball: Speed Boost e Reset.",
    code: `-- Módulo bladeball.lua (use o código completo salvo no chat)`
  },
  {
    path: "src/legacy/yurihubv6.lua",
    tag: "Legacy",
    desc: "Fallback para carregar yurihubv6.lua dos repositórios antigos.",
    code: `local HUB_URLS = {
	"https://raw.githubusercontent.com/garitogameslive-ui/murder-mystery-2/main/src/yurihubv6.lua",
	"https://raw.githubusercontent.com/garitogameslive-ui/Yuri-Hub-v6/main/src/yurihubv6.lua",
}
for _, url in ipairs(HUB_URLS) do
	local ok, src = pcall(function() return game:HttpGet(url .. "?t=" .. tostring(os.time())) end)
	if ok and type(src) == "string" and #src > 20 and not src:find("<!DOCTYPE html>", 1, true) then
		local fn = loadstring(src)
		if fn then task.spawn(fn); return end
	end
end`
  }
];

const state = {
  tag: "Todos",
  query: "",
  cacheBust: true,
  modalIndex: null,
  statusMap: {}
};

const el = {
  grid: document.getElementById("filesGrid"),
  tagBar: document.getElementById("tagBar"),
  searchInput: document.getElementById("searchInput"),
  loadstringCode: document.getElementById("loadstringCode"),
  toggleCacheBtn: document.getElementById("toggleCacheBtn"),
  copyLoadstringBtn: document.getElementById("copyLoadstringBtn"),
  checkRepoBtn: document.getElementById("checkRepoBtn"),
  exportJsonBtn: document.getElementById("exportJsonBtn"),
  modalBackdrop: document.getElementById("modalBackdrop"),
  modalTitle: document.getElementById("modalTitle"),
  modalCode: document.getElementById("modalCode"),
  copyModalBtn: document.getElementById("copyModalBtn"),
  downloadModalBtn: document.getElementById("downloadModalBtn"),
  closeModalBtn: document.getElementById("closeModalBtn"),
  toast: document.getElementById("toast")
};

let toastTimer = null;
function showToast(msg) {
  el.toast.textContent = msg;
  el.toast.classList.add("show");
  clearTimeout(toastTimer);
  toastTimer = setTimeout(() => el.toast.classList.remove("show"), 2000);
}

function copyText(text, label = "Texto") {
  navigator.clipboard?.writeText(text)
    .then(() => showToast(`${label} copiado!`))
    .catch(() => showToast("Não foi possível copiar"));
}

function buildLoadstring() {
  const baseUrl = `${RAW_BASE}src/LoadingScreenYuriHubV7.lua`;
  return state.cacheBust
    ? `loadstring(game:HttpGet("${baseUrl}?t=" .. tostring(os.time())))()`
    : `loadstring(game:HttpGet("${baseUrl}"))()`;
}

function renderLoadstring() {
  el.loadstringCode.textContent = buildLoadstring();
  el.toggleCacheBtn.textContent = state.cacheBust ? "Cache: ON" : "Cache: OFF";
}

function renderTags() {
  const tags = ["Todos", ...new Set(REPO_FILES.map((f) => f.tag))];
  el.tagBar.innerHTML = "";
  tags.forEach((tag) => {
    const btn = document.createElement("button");
    btn.textContent = tag;
    btn.className = state.tag === tag ? "tag active" : "tag";
    btn.addEventListener("click", () => {
      state.tag = tag;
      renderTags();
      renderGrid();
    });
    el.tagBar.appendChild(btn);
  });
}

function downloadFile(file) {
  const name = file.path.split("/").pop();
  const blob = new Blob([file.code], { type: "text/plain;charset=utf-8" });
  const url = URL.createObjectURL(blob);
  const a = document.createElement("a");
  a.href = url;
  a.download = name;
  a.click();
  URL.revokeObjectURL(url);
  showToast(`Baixado: ${name}`);
}

function openModal(index) {
  const file = REPO_FILES[index];
  if (!file) return;
  state.modalIndex = index;
  el.modalTitle.textContent = file.path;
  el.modalCode.textContent = file.code;
  el.modalBackdrop.classList.add("open");
}

function closeModal() {
  state.modalIndex = null;
  el.modalBackdrop.classList.remove("open");
}

function renderGrid() {
  const q = state.query.trim().toLowerCase();
  const filtered = REPO_FILES.filter((f) => {
    const okTag = state.tag === "Todos" || f.tag === state.tag;
    const okQuery = !q || f.path.toLowerCase().includes(q) || f.desc.toLowerCase().includes(q);
    return okTag && okQuery;
  });

  el.grid.innerHTML = "";
  filtered.forEach((f) => {
    const idx = REPO_FILES.indexOf(f);
    const st = state.statusMap[f.path];
    const card = document.createElement("article");
    card.className = "card file-card";
    card.innerHTML = `
      <div class="file-top">
        <span class="file-path">${f.path}</span>
        <span class="badge">${f.tag}${st ? ` • ${st}` : ""}</span>
      </div>
      <p class="file-desc">${f.desc}</p>
      <div class="file-actions">
        <button data-action="view" data-idx="${idx}">Ver</button>
        <button class="ghost" data-action="copy" data-idx="${idx}">Copiar</button>
        <button class="ghost" data-action="dl" data-idx="${idx}">.lua</button>
      </div>
    `;
    el.grid.appendChild(card);
  });
}

async function checkGitHub() {
  showToast("Verificando arquivos no GitHub...");
  await Promise.all(
    REPO_FILES.map(async (f) => {
      try {
        const res = await fetch(RAW_BASE + f.path, { method: "HEAD", cache: "no-store" });
        state.statusMap[f.path] = res.ok ? "ONLINE" : "404";
      } catch {
        state.statusMap[f.path] = "OFFLINE";
      }
    })
  );
  renderGrid();
  showToast("Status atualizado!");
}

el.grid.addEventListener("click", (ev) => {
  const btn = ev.target.closest("button[data-action]");
  if (!btn) return;
  const idx = Number(btn.dataset.idx);
  const file = REPO_FILES[idx];
  if (!file) return;
  if (btn.dataset.action === "view") openModal(idx);
  if (btn.dataset.action === "copy") copyText(file.code, file.path);
  if (btn.dataset.action === "dl") downloadFile(file);
});

el.searchInput.addEventListener("input", (ev) => {
  state.query = ev.target.value;
  renderGrid();
});

el.toggleCacheBtn.addEventListener("click", () => {
  state.cacheBust = !state.cacheBust;
  renderLoadstring();
});

el.copyLoadstringBtn.addEventListener("click", () => copyText(buildLoadstring(), "Loadstring"));
el.checkRepoBtn.addEventListener("click", checkGitHub);
el.exportJsonBtn.addEventListener("click", () => {
  const blob = new Blob([JSON.stringify({ repo: `${REPO_OWNER}/${REPO_NAME}`, files: REPO_FILES }, null, 2)], { type: "application/json" });
  const url = URL.createObjectURL(blob);
  const a = document.createElement("a");
  a.href = url;
  a.download = "yuri-hub-v7-manifest.json";
  a.click();
  URL.revokeObjectURL(url);
  showToast("Manifest exportado!");
});

el.copyModalBtn.addEventListener("click", () => {
  const file = REPO_FILES[state.modalIndex];
  if (file) copyText(file.code, file.path);
});
el.downloadModalBtn.addEventListener("click", () => {
  const file = REPO_FILES[state.modalIndex];
  if (file) downloadFile(file);
});
el.closeModalBtn.addEventListener("click", closeModal);
el.modalBackdrop.addEventListener("click", (ev) => {
  if (ev.target === el.modalBackdrop) closeModal();
});

renderLoadstring();
renderTags();
renderGrid();
