<!DOCTYPE html>
<html lang="pt-BR">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no" />
  <title>KRONO ET-84 — Calculadora Retrô</title>
  <style>
    :root {
      --bg-desk: #232220;
      --case-main: #d8d0c1;
      --case-light: #ebe4d7;
      --case-dark: #a99f8e;
      --lcd-bg: #8f9b78;
      --lcd-ink: #1e2618;
      --key-num: #f4efe6;
      --key-num-shadow: #b5ad9e;
      --key-op: #4a5568;
      --key-op-shadow: #2d3748;
      --key-ac: #c85a32;
      --key-ac-shadow: #8d391b;
      --key-eq: #2f6f5e;
      --key-eq-shadow: #1c473c;
    }

    * {
      box-sizing: border-box;
      -webkit-tap-highlight-color: transparent;
    }

    body {
      margin: 0;
      min-height: 100dvh;
      display: grid;
      place-items: center;
      padding: 14px;
      background: radial-gradient(circle at top, #353330, var(--bg-desk));
      font-family: ui-monospace, SFMono-Regular, Menlo, Monaco, Consolas, monospace;
    }

    .calc-shell {
      width: 100%;
      max-width: 390px;
      background: linear-gradient(160deg, var(--case-light), var(--case-main) 55%, var(--case-dark));
      border-radius: 26px;
      padding: 20px 18px 22px;
      box-shadow:
        0 20px 45px rgba(0, 0, 0, 0.55),
        inset 0 2px 2px rgba(255, 255, 255, 0.65),
        inset 0 -5px 10px rgba(0, 0, 0, 0.22);
      border: 2px solid #968c7b;
    }

    .top-bar {
      display: flex;
      justify-content: space-between;
      align-items: center;
      margin-bottom: 12px;
      padding: 0 4px;
    }

    .brand {
      font-size: 0.78rem;
      font-weight: 800;
      letter-spacing: 0.14em;
      color: #3f3b35;
    }

    .solar-panel {
      width: 118px;
      height: 26px;
      border-radius: 5px;
      background: repeating-linear-gradient(
        90deg,
        #2d1e17 0 26px,
        #4a3529 26px 28px
      );
      border: 2px solid #6e6558;
      box-shadow: inset 0 2px 5px rgba(0, 0, 0, 0.65);
    }

    .lcd-bezel {
      background: #3a3732;
      border-radius: 14px;
      padding: 10px;
      margin-bottom: 16px;
      box-shadow: inset 0 3px 8px rgba(0, 0, 0, 0.65);
    }

    .lcd {
      background: var(--lcd-bg);
      color: var(--lcd-ink);
      border-radius: 8px;
      padding: 10px 12px 12px;
      box-shadow: inset 0 2px 6px rgba(0, 0, 0, 0.32);
    }

    .lcd-meta {
      display: flex;
      justify-content: space-between;
      font-size: 0.72rem;
      font-weight: 700;
      min-height: 16px;
      opacity: 0.85;
    }

    .lcd-expr {
      text-align: right;
      font-size: 0.82rem;
      min-height: 18px;
      opacity: 0.78;
      overflow: hidden;
      text-overflow: ellipsis;
      white-space: nowrap;
    }

    .lcd-main {
      text-align: right;
      font-size: clamp(1.85rem, 8vw, 2.45rem);
      font-weight: 800;
      line-height: 1.15;
      overflow: hidden;
      text-overflow: ellipsis;
      white-space: nowrap;
    }

    .keypad {
      display: grid;
      grid-template-columns: repeat(4, 1fr);
      gap: 10px;
    }

    button.key {
      appearance: none;
      border: none;
      border-radius: 12px;
      min-height: 56px;
      font-family: inherit;
      font-size: 1.12rem;
      font-weight: 700;
      cursor: pointer;
      color: #222;
      background: var(--key-num);
      box-shadow: 0 5px 0 var(--key-num-shadow), 0 7px 12px rgba(0, 0, 0, 0.22);
      transition: transform 0.06s ease, box-shadow 0.06s ease;
      user-select: none;
      touch-action: manipulation;
    }

    button.key:active,
    button.key.pressed {
      transform: translateY(4px);
      box-shadow: 0 1px 0 var(--key-num-shadow), 0 2px 4px rgba(0, 0, 0, 0.25);
    }

    button.key.op {
      background: var(--key-op);
      color: #f8fafc;
      box-shadow: 0 5px 0 var(--key-op-shadow), 0 7px 12px rgba(0, 0, 0, 0.25);
    }

    button.key.op:active,
    button.key.op.pressed {
      box-shadow: 0 1px 0 var(--key-op-shadow);
    }

    button.key.ac {
      background: var(--key-ac);
      color: #fff;
      box-shadow: 0 5px 0 var(--key-ac-shadow), 0 7px 12px rgba(0, 0, 0, 0.25);
    }

    button.key.ac:active,
    button.key.ac.pressed {
      box-shadow: 0 1px 0 var(--key-ac-shadow);
    }

    button.key.eq {
      background: var(--key-eq);
      color: #fff;
      box-shadow: 0 5px 0 var(--key-eq-shadow), 0 7px 12px rgba(0, 0, 0, 0.25);
    }

    button.key.eq:active,
    button.key.eq.pressed {
      box-shadow: 0 1px 0 var(--key-eq-shadow);
    }

    button.key.mem {
      min-height: 42px;
      font-size: 0.85rem;
      background: #cfc6b5;
      box-shadow: 0 4px 0 #8d8475, 0 5px 8px rgba(0, 0, 0, 0.2);
    }

    button.key.span-2 {
      grid-column: span 2;
    }
  </style>
</head>
<body>
  <main class="calc-shell" aria-label="Calculadora retrô">
    <div class="top-bar">
      <span class="brand">KRONO ET-84</span>
      <div class="solar-panel" aria-hidden="true"></div>
    </div>

    <section class="lcd-bezel">
      <div class="lcd">
        <div class="lcd-meta">
          <span id="memIndicator"></span>
          <span id="opIndicator"></span>
        </div>
        <div class="lcd-expr" id="exprDisplay"></div>
        <div class="lcd-main" id="mainDisplay">0</div>
      </div>
    </section>

    <section class="keypad" id="keypad">
      <button class="key mem" data-action="mc">MC</button>
      <button class="key mem" data-action="mr">MR</button>
      <button class="key mem" data-action="m-minus">M−</button>
      <button class="key mem" data-action="m-plus">M+</button>

      <button class="key ac" data-action="ac">AC</button>
      <button class="key op" data-action="del">DEL</button>
      <button class="key op" data-action="percent">%</button>
      <button class="key op" data-action="op" data-value="/">÷</button>

      <button class="key" data-action="digit" data-value="7">7</button>
      <button class="key" data-action="digit" data-value="8">8</button>
      <button class="key" data-action="digit" data-value="9">9</button>
      <button class="key op" data-action="op" data-value="*">×</button>

      <button class="key" data-action="digit" data-value="4">4</button>
      <button class="key" data-action="digit" data-value="5">5</button>
      <button class="key" data-action="digit" data-value="6">6</button>
      <button class="key op" data-action="op" data-value="-">−</button>

      <button class="key" data-action="digit" data-value="1">1</button>
      <button class="key" data-action="digit" data-value="2">2</button>
      <button class="key" data-action="digit" data-value="3">3</button>
      <button class="key op" data-action="op" data-value="+">+</button>

      <button class="key op" data-action="sign">+/−</button>
      <button class="key" data-action="digit" data-value="0">0</button>
      <button class="key" data-action="digit" data-value=".">.</button>
      <button class="key eq" data-action="equals">=</button>
    </section>
  </main>

  <script>
    const state = {
      current: "0",
      previous: null,
      operator: null,
      waitingForNew: false,
      memory: 0,
      lastExpr: ""
    };

    const mainDisplay = document.getElementById("mainDisplay");
    const exprDisplay = document.getElementById("exprDisplay");
    const memIndicator = document.getElementById("memIndicator");
    const opIndicator = document.getElementById("opIndicator");

    const opSymbols = { "+": "+", "-": "−", "*": "×", "/": "÷" };

    function formatNumber(numStr) {
      if (numStr === "Erro") return numStr;
      const [intPart, decPart] = numStr.split(".");
      const n = Number(intPart);
      if (!Number.isFinite(n)) return "Erro";
      const formattedInt = n.toLocaleString("pt-BR");
      return decPart !== undefined ? `${formattedInt},${decPart}` : formattedInt;
    }

    function render() {
      mainDisplay.textContent = formatNumber(state.current);
      exprDisplay.textContent = state.lastExpr;
      memIndicator.textContent = state.memory !== 0 ? "M" : "";
      opIndicator.textContent = state.operator ? opSymbols[state.operator] : "";
    }

    function compute(a, b, op) {
      if (op === "+") return a + b;
      if (op === "-") return a - b;
      if (op === "*") return a * b;
      if (op === "/") return b === 0 ? NaN : a / b;
      return b;
    }

    function inputDigit(d) {
      if (state.current === "Erro") {
        state.current = d === "." ? "0." : d;
        state.waitingForNew = false;
        return;
      }
      if (state.waitingForNew) {
        state.current = d === "." ? "0." : d;
        state.waitingForNew = false;
        return;
      }
      if (d === "." && state.current.includes(".")) return;
      if (state.current === "0" && d !== ".") {
        state.current = d;
      } else if (state.current.length < 12) {
        state.current += d;
      }
    }

    function handleAction(action, value) {
      const val = Number(state.current);

      switch (action) {
        case "digit":
          inputDigit(value);
          break;
        case "ac":
          state.current = "0";
          state.previous = null;
          state.operator = null;
          state.waitingForNew = false;
          state.lastExpr = "";
          break;
        case "del":
          if (state.waitingForNew || state.current === "Erro") break;
          state.current = state.current.length > 1 ? state.current.slice(0, -1) : "0";
          break;
        case "sign":
          if (state.current !== "0" && state.current !== "Erro") {
            state.current = state.current.startsWith("-")
              ? state.current.slice(1)
              : "-" + state.current;
          }
          break;
        case "percent":
          if (state.current !== "Erro") {
            const base = state.previous !== null ? state.previous : 1;
            const pct = state.previous !== null ? (base * val) / 100 : val / 100;
            state.current = String(Number(pct.toPrecision(10)));
          }
          break;
        case "op":
          if (state.current === "Erro") break;
          if (state.previous !== null && state.operator && !state.waitingForNew) {
            const res = compute(state.previous, val, state.operator);
            if (!Number.isFinite(res)) {
              state.current = "Erro";
              state.previous = null;
              state.operator = null;
              break;
            }
            state.previous = res;
            state.current = String(Number(res.toPrecision(10)));
          } else {
            state.previous = val;
          }
          state.operator = value;
          state.waitingForNew = true;
          state.lastExpr = `${formatNumber(state.current)} ${opSymbols[value]}`;
          break;
        case "equals":
          if (state.previous === null || !state.operator) break;
          const res = compute(state.previous, val, state.operator);
          state.lastExpr = `${formatNumber(String(state.previous))} ${opSymbols[state.operator]} ${formatNumber(state.current)} =`;
          if (!Number.isFinite(res)) {
            state.current = "Erro";
          } else {
            state.current = String(Number(res.toPrecision(10)));
          }
          state.previous = null;
          state.operator = null;
          state.waitingForNew = true;
          break;
        case "mc":
          state.memory = 0;
          break;
        case "mr":
          state.current = String(state.memory);
          state.waitingForNew = true;
          break;
        case "m-plus":
          if (Number.isFinite(val)) state.memory += val;
          state.waitingForNew = true;
          break;
        case "m-minus":
          if (Number.isFinite(val)) state.memory -= val;
          state.waitingForNew = true;
          break;
      }
      render();
    }

    document.getElementById("keypad").addEventListener("click", (e) => {
      const btn = e.target.closest("button.key");
      if (!btn) return;
      handleAction(btn.dataset.action, btn.dataset.value);
    });

    function pressVisual(selector) {
      const el = document.querySelector(selector);
      if (!el) return;
      el.classList.add("pressed");
      setTimeout(() => el.classList.remove("pressed"), 110);
    }

    window.addEventListener("keydown", (e) => {
      const k = e.key;
      if (/^[0-9.]$/.test(k)) {
        pressVisual(`button[data-value="${k}"]`);
        handleAction("digit", k);
      } else if (["+", "-", "*", "/"].includes(k)) {
        pressVisual(`button[data-value="${k}"]`);
        handleAction("op", k);
      } else if (k === "Enter" || k === "=") {
        e.preventDefault();
        pressVisual('button[data-action="equals"]');
        handleAction("equals");
      } else if (k === "Backspace") {
        pressVisual('button[data-action="del"]');
        handleAction("del");
      } else if (k === "Escape") {
        pressVisual('button[data-action="ac"]');
        handleAction("ac");
      } else if (k === "%") {
        pressVisual('button[data-action="percent"]');
        handleAction("percent");
      }
    });

    render();
  </script>
</body>
</html><!DOCTYPE html>
<html lang="pt-BR">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no" />
  <title>KRONO ET-84 — Calculadora Retrô</title>
  <style>
    :root {
      --bg-desk: #232220;
      --case-main: #d8d0c1;
      --case-light: #ebe4d7;
      --case-dark: #a99f8e;
      --lcd-bg: #8f9b78;
      --lcd-ink: #1e2618;
      --key-num: #f4efe6;
      --key-num-shadow: #b5ad9e;
      --key-op: #4a5568;
      --key-op-shadow: #2d3748;
      --key-ac: #c85a32;
      --key-ac-shadow: #8d391b;
      --key-eq: #2f6f5e;
      --key-eq-shadow: #1c473c;
    }

    * {
      box-sizing: border-box;
      -webkit-tap-highlight-color: transparent;
    }

    body {
      margin: 0;
      min-height: 100dvh;
      display: grid;
      place-items: center;
      padding: 14px;
      background: radial-gradient(circle at top, #353330, var(--bg-desk));
      font-family: ui-monospace, SFMono-Regular, Menlo, Monaco, Consolas, monospace;
    }

    .calc-shell {
      width: 100%;
      max-width: 390px;
      background: linear-gradient(160deg, var(--case-light), var(--case-main) 55%, var(--case-dark));
      border-radius: 26px;
      padding: 20px 18px 22px;
      box-shadow:
        0 20px 45px rgba(0, 0, 0, 0.55),
        inset 0 2px 2px rgba(255, 255, 255, 0.65),
        inset 0 -5px 10px rgba(0, 0, 0, 0.22);
      border: 2px solid #968c7b;
    }

    .top-bar {
      display: flex;
      justify-content: space-between;
      align-items: center;
      margin-bottom: 12px;
      padding: 0 4px;
    }

    .brand {
      font-size: 0.78rem;
      font-weight: 800;
      letter-spacing: 0.14em;
      color: #3f3b35;
    }

    .solar-panel {
      width: 118px;
      height: 26px;
      border-radius: 5px;
      background: repeating-linear-gradient(
        90deg,
        #2d1e17 0 26px,
        #4a3529 26px 28px
      );
      border: 2px solid #6e6558;
      box-shadow: inset 0 2px 5px rgba(0, 0, 0, 0.65);
    }

    .lcd-bezel {
      background: #3a3732;
      border-radius: 14px;
      padding: 10px;
      margin-bottom: 16px;
      box-shadow: inset 0 3px 8px rgba(0, 0, 0, 0.65);
    }

    .lcd {
      background: var(--lcd-bg);
      color: var(--lcd-ink);
      border-radius: 8px;
      padding: 10px 12px 12px;
      box-shadow: inset 0 2px 6px rgba(0, 0, 0, 0.32);
    }

    .lcd-meta {
      display: flex;
      justify-content: space-between;
      font-size: 0.72rem;
      font-weight: 700;
      min-height: 16px;
      opacity: 0.85;
    }

    .lcd-expr {
      text-align: right;
      font-size: 0.82rem;
      min-height: 18px;
      opacity: 0.78;
      overflow: hidden;
      text-overflow: ellipsis;
      white-space: nowrap;
    }

    .lcd-main {
      text-align: right;
      font-size: clamp(1.85rem, 8vw, 2.45rem);
      font-weight: 800;
      line-height: 1.15;
      overflow: hidden;
      text-overflow: ellipsis;
      white-space: nowrap;
    }

    .keypad {
      display: grid;
      grid-template-columns: repeat(4, 1fr);
      gap: 10px;
    }

    button.key {
      appearance: none;
      border: none;
      border-radius: 12px;
      min-height: 56px;
      font-family: inherit;
      font-size: 1.12rem;
      font-weight: 700;
      cursor: pointer;
      color: #222;
      background: var(--key-num);
      box-shadow: 0 5px 0 var(--key-num-shadow), 0 7px 12px rgba(0, 0, 0, 0.22);
      transition: transform 0.06s ease, box-shadow 0.06s ease;
      user-select: none;
      touch-action: manipulation;
    }

    button.key:active,
    button.key.pressed {
      transform: translateY(4px);
      box-shadow: 0 1px 0 var(--key-num-shadow), 0 2px 4px rgba(0, 0, 0, 0.25);
    }

    button.key.op {
      background: var(--key-op);
      color: #f8fafc;
      box-shadow: 0 5px 0 var(--key-op-shadow), 0 7px 12px rgba(0, 0, 0, 0.25);
    }

    button.key.op:active,
    button.key.op.pressed {
      box-shadow: 0 1px 0 var(--key-op-shadow);
    }

    button.key.ac {
      background: var(--key-ac);
      color: #fff;
      box-shadow: 0 5px 0 var(--key-ac-shadow), 0 7px 12px rgba(0, 0, 0, 0.25);
    }

    button.key.ac:active,
    button.key.ac.pressed {
      box-shadow: 0 1px 0 var(--key-ac-shadow);
    }

    button.key.eq {
      background: var(--key-eq);
      color: #fff;
      box-shadow: 0 5px 0 var(--key-eq-shadow), 0 7px 12px rgba(0, 0, 0, 0.25);
    }

    button.key.eq:active,
    button.key.eq.pressed {
      box-shadow: 0 1px 0 var(--key-eq-shadow);
    }

    button.key.mem {
      min-height: 42px;
      font-size: 0.85rem;
      background: #cfc6b5;
      box-shadow: 0 4px 0 #8d8475, 0 5px 8px rgba(0, 0, 0, 0.2);
    }

    button.key.span-2 {
      grid-column: span 2;
    }
  </style>
</head>
<body>
  <main class="calc-shell" aria-label="Calculadora retrô">
    <div class="top-bar">
      <span class="brand">KRONO ET-84</span>
      <div class="solar-panel" aria-hidden="true"></div>
    </div>

    <section class="lcd-bezel">
      <div class="lcd">
        <div class="lcd-meta">
          <span id="memIndicator"></span>
          <span id="opIndicator"></span>
        </div>
        <div class="lcd-expr" id="exprDisplay"></div>
        <div class="lcd-main" id="mainDisplay">0</div>
      </div>
    </section>

    <section class="keypad" id="keypad">
      <button class="key mem" data-action="mc">MC</button>
      <button class="key mem" data-action="mr">MR</button>
      <button class="key mem" data-action="m-minus">M−</button>
      <button class="key mem" data-action="m-plus">M+</button>

      <button class="key ac" data-action="ac">AC</button>
      <button class="key op" data-action="del">DEL</button>
      <button class="key op" data-action="percent">%</button>
      <button class="key op" data-action="op" data-value="/">÷</button>

      <button class="key" data-action="digit" data-value="7">7</button>
      <button class="key" data-action="digit" data-value="8">8</button>
      <button class="key" data-action="digit" data-value="9">9</button>
      <button class="key op" data-action="op" data-value="*">×</button>

      <button class="key" data-action="digit" data-value="4">4</button>
      <button class="key" data-action="digit" data-value="5">5</button>
      <button class="key" data-action="digit" data-value="6">6</button>
      <button class="key op" data-action="op" data-value="-">−</button>

      <button class="key" data-action="digit" data-value="1">1</button>
      <button class="key" data-action="digit" data-value="2">2</button>
      <button class="key" data-action="digit" data-value="3">3</button>
      <button class="key op" data-action="op" data-value="+">+</button>

      <button class="key op" data-action="sign">+/−</button>
      <button class="key" data-action="digit" data-value="0">0</button>
      <button class="key" data-action="digit" data-value=".">.</button>
      <button class="key eq" data-action="equals">=</button>
    </section>
  </main>

  <script>
    const state = {
      current: "0",
      previous: null,
      operator: null,
      waitingForNew: false,
      memory: 0,
      lastExpr: ""
    };

    const mainDisplay = document.getElementById("mainDisplay");
    const exprDisplay = document.getElementById("exprDisplay");
    const memIndicator = document.getElementById("memIndicator");
    const opIndicator = document.getElementById("opIndicator");

    const opSymbols = { "+": "+", "-": "−", "*": "×", "/": "÷" };

    function formatNumber(numStr) {
      if (numStr === "Erro") return numStr;
      const [intPart, decPart] = numStr.split(".");
      const n = Number(intPart);
      if (!Number.isFinite(n)) return "Erro";
      const formattedInt = n.toLocaleString("pt-BR");
      return decPart !== undefined ? `${formattedInt},${decPart}` : formattedInt;
    }

    function render() {
      mainDisplay.textContent = formatNumber(state.current);
      exprDisplay.textContent = state.lastExpr;
      memIndicator.textContent = state.memory !== 0 ? "M" : "";
      opIndicator.textContent = state.operator ? opSymbols[state.operator] : "";
    }

    function compute(a, b, op) {
      if (op === "+") return a + b;
      if (op === "-") return a - b;
      if (op === "*") return a * b;
      if (op === "/") return b === 0 ? NaN : a / b;
      return b;
    }

    function inputDigit(d) {
      if (state.current === "Erro") {
        state.current = d === "." ? "0." : d;
        state.waitingForNew = false;
        return;
      }
      if (state.waitingForNew) {
        state.current = d === "." ? "0." : d;
        state.waitingForNew = false;
        return;
      }
      if (d === "." && state.current.includes(".")) return;
      if (state.current === "0" && d !== ".") {
        state.current = d;
      } else if (state.current.length < 12) {
        state.current += d;
      }
    }

    function handleAction(action, value) {
      const val = Number(state.current);

      switch (action) {
        case "digit":
          inputDigit(value);
          break;
        case "ac":
          state.current = "0";
          state.previous = null;
          state.operator = null;
          state.waitingForNew = false;
          state.lastExpr = "";
          break;
        case "del":
          if (state.waitingForNew || state.current === "Erro") break;
          state.current = state.current.length > 1 ? state.current.slice(0, -1) : "0";
          break;
        case "sign":
          if (state.current !== "0" && state.current !== "Erro") {
            state.current = state.current.startsWith("-")
              ? state.current.slice(1)
              : "-" + state.current;
          }
          break;
        case "percent":
          if (state.current !== "Erro") {
            const base = state.previous !== null ? state.previous : 1;
            const pct = state.previous !== null ? (base * val) / 100 : val / 100;
            state.current = String(Number(pct.toPrecision(10)));
          }
          break;
        case "op":
          if (state.current === "Erro") break;
          if (state.previous !== null && state.operator && !state.waitingForNew) {
            const res = compute(state.previous, val, state.operator);
            if (!Number.isFinite(res)) {
              state.current = "Erro";
              state.previous = null;
              state.operator = null;
              break;
            }
            state.previous = res;
            state.current = String(Number(res.toPrecision(10)));
          } else {
            state.previous = val;
          }
          state.operator = value;
          state.waitingForNew = true;
          state.lastExpr = `${formatNumber(state.current)} ${opSymbols[value]}`;
          break;
        case "equals":
          if (state.previous === null || !state.operator) break;
          const res = compute(state.previous, val, state.operator);
          state.lastExpr = `${formatNumber(String(state.previous))} ${opSymbols[state.operator]} ${formatNumber(state.current)} =`;
          if (!Number.isFinite(res)) {
            state.current = "Erro";
          } else {
            state.current = String(Number(res.toPrecision(10)));
          }
          state.previous = null;
          state.operator = null;
          state.waitingForNew = true;
          break;
        case "mc":
          state.memory = 0;
          break;
        case "mr":
          state.current = String(state.memory);
          state.waitingForNew = true;
          break;
        case "m-plus":
          if (Number.isFinite(val)) state.memory += val;
          state.waitingForNew = true;
          break;
        case "m-minus":
          if (Number.isFinite(val)) state.memory -= val;
          state.waitingForNew = true;
          break;
      }
      render();
    }

    document.getElementById("keypad").addEventListener("click", (e) => {
      const btn = e.target.closest("button.key");
      if (!btn) return;
      handleAction(btn.dataset.action, btn.dataset.value);
    });

    function pressVisual(selector) {
      const el = document.querySelector(selector);
      if (!el) return;
      el.classList.add("pressed");
      setTimeout(() => el.classList.remove("pressed"), 110);
    }

    window.addEventListener("keydown", (e) => {
      const k = e.key;
      if (/^[0-9.]$/.test(k)) {
        pressVisual(`button[data-value="${k}"]`);
        handleAction("digit", k);
      } else if (["+", "-", "*", "/"].includes(k)) {
        pressVisual(`button[data-value="${k}"]`);
        handleAction("op", k);
      } else if (k === "Enter" || k === "=") {
        e.preventDefault();
        pressVisual('button[data-action="equals"]');
        handleAction("equals");
      } else if (k === "Backspace") {
        pressVisual('button[data-action="del"]');
        handleAction("del");
      } else if (k === "Escape") {
        pressVisual('button[data-action="ac"]');
        handleAction("ac");
      } else if (k === "%") {
        pressVisual('button[data-action="percent"]');
        handleAction("percent");
      }
    });

    render();
  </script>
</body>
</html>