
(function () {
  var input = document.getElementById("search"), list = document.getElementById("results"), sel = -1;
  function render(q) {
    list.innerHTML = ""; sel = -1;
    if (!q) return;
    q = q.toLowerCase();
    var hits = SEARCH.map(function (e) {
      var n = e.n.toLowerCase(), score = n === q ? 0 : n.indexOf(q) === 0 ? 1 : n.indexOf("." + q) >= 0 ? 2 :
        n.indexOf(q) >= 0 ? 3 : e.d.toLowerCase().indexOf(q) >= 0 ? 4 : 9;
      return [score, e];
    }).filter(function (h) { return h[0] < 9; }).sort(function (a, b) { return a[0] - b[0] || a[1].n.length - b[1].n.length; }).slice(0, 14);
    hits.forEach(function (h) {
      var li = document.createElement("li"), a = document.createElement("a");
      a.href = ROOT + h[1].u;
      a.innerHTML = '<span class="kind"></span><code></code><small></small>';
      a.querySelector(".kind").textContent = h[1].k; a.querySelector("code").textContent = h[1].n;
      a.querySelector("small").textContent = h[1].d;
      li.appendChild(a); list.appendChild(li);
    });
  }
  input.addEventListener("input", function () { render(input.value.trim()); });
  input.addEventListener("keydown", function (ev) {
    var links = list.querySelectorAll("a");
    if (ev.key === "ArrowDown" || ev.key === "ArrowUp") {
      ev.preventDefault(); sel = Math.max(0, Math.min(links.length - 1, sel + (ev.key === "ArrowDown" ? 1 : -1)));
      links.forEach(function (l, i) { l.classList.toggle("sel", i === sel); });
    } else if (ev.key === "Enter" && links.length) { location.href = links[Math.max(0, sel)].href; }
  });
  document.addEventListener("keydown", function (ev) {
    if (ev.key === "/" && document.activeElement !== input) { ev.preventDefault(); input.focus(); }
  });
  document.querySelectorAll("pre .copy").forEach(function (b) {
    b.addEventListener("click", function () {
      var text = b.parentNode.querySelector("code").innerText;
      if (navigator.clipboard) navigator.clipboard.writeText(text).then(function () { b.textContent = "copied"; setTimeout(function () { b.textContent = "copy"; }, 1200); });
    });
  });
  var cur = document.querySelector("nav a.current"), side = document.getElementById("side");
  if (cur && side) side.scrollTop = Math.max(0, cur.offsetTop - side.clientHeight / 2);
})();

(function () {
  var a = document.querySelector(".style-switch");
  if (!a || !window.URL) return;
  var to = a.getAttribute("data-to");
  var root = new URL(ROOT || "./", location.href).href;
  var rel = location.href.indexOf(root) === 0 ? location.href.slice(root.length) : "";
  a.href = to === "classic" ? root + "classic/" + rel : new URL("../", root).href + rel;
  a.addEventListener("click", function () { try { localStorage.setItem("docs-style", to); } catch (e) {} });
})();
