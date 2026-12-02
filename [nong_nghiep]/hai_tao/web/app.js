'use strict';

// Vẽ cây táo trên canvas: thân có vỏ sần, cành, và tán gồm hàng nghìn lá nhỏ
// đổ bóng theo nguồn sáng phía trên bên trái. Dùng số ngẫu nhiên có seed để cây
// lần nào mở cũng giống nhau.
let treeDrawn = false;
function drawTree() {
    const canvas = document.getElementById('tree');
    if (!canvas || treeDrawn) return;
    treeDrawn = true;

    const W = 400;
    const H = 360;
    const scale = Math.min(2, window.devicePixelRatio || 1) * 1.5;
    canvas.width = W * scale;
    canvas.height = H * scale;
    const ctx = canvas.getContext('2d');
    ctx.scale(scale, scale);

    function mulberry32(seed) {
        return function () {
            seed |= 0;
            seed = (seed + 0x6d2b79f5) | 0;
            let t = Math.imul(seed ^ (seed >>> 15), 1 | seed);
            t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t;
            return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
        };
    }
    const rand = mulberry32(20261202);
    const between = (a, b) => a + rand() * (b - a);

    // Các cụm lá tạo nên tán (cùng vùng với chỗ đặt táo trong app.js)
    const clusters = [
        { x: 200, y: 112, r: 88 },
        { x: 122, y: 146, r: 62 },
        { x: 280, y: 146, r: 62 },
        { x: 150, y: 78, r: 60 },
        { x: 252, y: 78, r: 60 },
        { x: 200, y: 50, r: 52 },
        { x: 92, y: 110, r: 40 },
        { x: 310, y: 108, r: 40 },
        { x: 200, y: 176, r: 56 },
    ];
    const light = { x: 110, y: 20 };

    function drawTrunk() {
        const grad = ctx.createLinearGradient(178, 0, 222, 0);
        grad.addColorStop(0, '#3b2414');
        grad.addColorStop(0.35, '#6b4428');
        grad.addColorStop(0.6, '#7d5232');
        grad.addColorStop(1, '#2f1c0f');
        ctx.fillStyle = grad;
        ctx.beginPath();
        ctx.moveTo(176, 360);
        ctx.bezierCurveTo(182, 300, 186, 250, 188, 190);
        ctx.lineTo(212, 190);
        ctx.bezierCurveTo(214, 250, 218, 300, 226, 360);
        ctx.closePath();
        ctx.fill();

        // Rễ loe ở gốc
        ctx.beginPath();
        ctx.moveTo(160, 360);
        ctx.quadraticCurveTo(182, 345, 184, 320);
        ctx.lineTo(218, 320);
        ctx.quadraticCurveTo(220, 345, 244, 360);
        ctx.closePath();
        ctx.fill();

        // Vân vỏ cây
        ctx.lineCap = 'round';
        for (let i = 0; i < 46; i++) {
            const x = between(184, 216);
            const y = between(200, 350);
            const len = between(10, 34);
            ctx.strokeStyle = rand() < 0.7 ? 'rgba(30, 16, 6, 0.55)' : 'rgba(160, 120, 80, 0.35)';
            ctx.lineWidth = between(0.6, 1.6);
            ctx.beginPath();
            ctx.moveTo(x, y);
            ctx.quadraticCurveTo(x + between(-3, 3), y + len / 2, x + between(-2, 2), y + len);
            ctx.stroke();
        }
    }

    function branch(x1, y1, cx, cy, x2, y2, w) {
        ctx.strokeStyle = '#4a2e19';
        ctx.lineWidth = w;
        ctx.lineCap = 'round';
        ctx.beginPath();
        ctx.moveTo(x1, y1);
        ctx.quadraticCurveTo(cx, cy, x2, y2);
        ctx.stroke();
        ctx.strokeStyle = 'rgba(140, 100, 60, 0.35)';
        ctx.lineWidth = w * 0.3;
        ctx.beginPath();
        ctx.moveTo(x1 - w * 0.2, y1);
        ctx.quadraticCurveTo(cx - w * 0.2, cy, x2, y2);
        ctx.stroke();
    }

    function drawBranches() {
        branch(196, 200, 170, 170, 120, 150, 9);
        branch(204, 200, 236, 168, 286, 148, 9);
        branch(200, 196, 196, 140, 200, 70, 10);
        branch(150, 168, 140, 120, 150, 84, 5);
        branch(262, 164, 266, 118, 252, 84, 5);
        branch(198, 120, 170, 100, 160, 60, 4);
        branch(202, 130, 236, 110, 250, 60, 4);
        branch(124, 152, 100, 140, 88, 112, 4);
        branch(280, 150, 300, 136, 312, 108, 4);
    }

    // Một chiếc lá: hình thoi bo cong, có gân giữa
    function leaf(x, y, len, wid, angle, color, vein) {
        ctx.save();
        ctx.translate(x, y);
        ctx.rotate(angle);
        ctx.fillStyle = color;
        ctx.beginPath();
        ctx.moveTo(-len / 2, 0);
        ctx.quadraticCurveTo(0, -wid, len / 2, 0);
        ctx.quadraticCurveTo(0, wid, -len / 2, 0);
        ctx.fill();
        if (vein) {
            ctx.strokeStyle = vein;
            ctx.lineWidth = 0.5;
            ctx.beginPath();
            ctx.moveTo(-len / 2, 0);
            ctx.lineTo(len / 2, 0);
            ctx.stroke();
        }
        ctx.restore();
    }

    function inCanopy(x, y) {
        return clusters.some((c) => Math.hypot(x - c.x, y - c.y) < c.r);
    }

    // layer: 0 = lá phía sau (tối), 1 = giữa, 2 = phía trước (sáng)
    function drawLeaves(layer, count) {
        const spread = [1.05, 0.95, 0.8][layer];
        for (let i = 0; i < count; i++) {
            const c = clusters[Math.floor(rand() * clusters.length)];
            const a = rand() * Math.PI * 2;
            const r = Math.sqrt(rand()) * c.r * spread;
            const x = c.x + Math.cos(a) * r;
            const y = c.y + Math.sin(a) * r;
            if (layer > 0 && !inCanopy(x, y)) continue;

            // Gần nguồn sáng thì sáng hơn, phía dưới trong tán thì tối hơn
            const toLight = Math.hypot(x - light.x, y - light.y);
            const shade = Math.max(0, Math.min(1, 1 - (toLight - 60) / 300));
            const base = [14, 22, 30][layer];
            const lightness = base + shade * [10, 16, 22][layer] + between(-4, 4);
            const hue = between(88, 118);
            const sat = between(38, 58);
            const color = `hsl(${hue}, ${sat}%, ${lightness}%)`;
            const vein = layer === 2 && rand() < 0.5 ? `hsla(${hue}, 40%, ${lightness + 14}%, 0.7)` : null;
            leaf(x, y, between(8, 14), between(2.6, 4.2), rand() * Math.PI * 2, color, vein);
        }
    }

    function drawShadow() {
        const g = ctx.createRadialGradient(215, 175, 10, 215, 175, 110);
        g.addColorStop(0, 'rgba(8, 20, 6, 0.45)');
        g.addColorStop(1, 'rgba(8, 20, 6, 0)');
        // Chỉ tô bóng bên trong tán, không lem ra nền
        ctx.save();
        ctx.beginPath();
        clusters.forEach((c) => {
            ctx.moveTo(c.x + c.r * 0.9, c.y);
            ctx.arc(c.x, c.y, c.r * 0.9, 0, Math.PI * 2);
        });
        ctx.clip();
        ctx.fillStyle = g;
        ctx.fillRect(0, 0, W, H);
        ctx.restore();
    }

    function drawGrass() {
        for (let i = 0; i < 160; i++) {
            const x = between(120, 290);
            const h = between(4, 12);
            ctx.strokeStyle = `hsl(${between(85, 105)}, 45%, ${between(28, 42)}%)`;
            ctx.lineWidth = 1;
            ctx.beginPath();
            ctx.moveTo(x, 360);
            ctx.quadraticCurveTo(x + between(-3, 3), 360 - h / 2, x + between(-4, 4), 360 - h);
            ctx.stroke();
        }
    }

    drawTrunk();
    drawLeaves(0, 1700);
    drawBranches();
    drawShadow();
    drawLeaves(1, 1900);
    drawLeaves(2, 1400);
    drawGrass();
}

const inGame = typeof window.GetParentResourceName === 'function';
const game = document.getElementById('game');
const field = document.getElementById('field');
const applesLayer = document.getElementById('apples');
const basket = document.getElementById('basket');
const pile = document.getElementById('pile');
const countLabel = document.getElementById('count');
const doneBanner = document.getElementById('done');
const appleTemplate = document.getElementById('apple-template');

const APPLE_W = 40;
const APPLE_H = 44;
// Tán cây trong hình (đơn vị px của khung #field): hình elip quanh tâm tán
const CANOPY = { cx: 200, cy: 118, rx: 125, ry: 82 };

let total = 0;
let collected = 0;
let finished = false;

function post(name, data = {}) {
    if (!inGame) {
        console.log('[hai_tao] ' + name, data);
        return;
    }
    fetch(`https://${window.GetParentResourceName()}/${name}`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json; charset=UTF-8' },
        body: JSON.stringify(data),
    }).catch(() => {});
}

function appleSvg() {
    return appleTemplate.content.firstElementChild.cloneNode(true);
}

// Chọn vị trí ngẫu nhiên trong tán, các quả không chồng lên nhau
function randomSpots(n) {
    const spots = [];
    let tries = 0;
    while (spots.length < n && tries < 2000) {
        tries++;
        const angle = Math.random() * Math.PI * 2;
        const r = Math.sqrt(Math.random()) * 0.85;
        const x = CANOPY.cx + Math.cos(angle) * CANOPY.rx * r;
        const y = CANOPY.cy + Math.sin(angle) * CANOPY.ry * r;
        if (spots.every((s) => Math.hypot(s.x - x, s.y - y) > 50)) spots.push({ x, y });
    }
    return spots;
}

function updateCount() {
    countLabel.textContent = `${collected} / ${total}`;
}

function addToPile() {
    const small = document.createElement('div');
    small.className = 'apple-small';
    small.appendChild(appleSvg());
    const row = Math.floor((collected - 1) / 4);
    const col = (collected - 1) % 4;
    small.style.left = `${col * 26 + (row % 2) * 12}px`;
    small.style.bottom = `${row * 12}px`;
    pile.appendChild(small);
}

function isOverBasket(el) {
    const a = el.getBoundingClientRect();
    const b = basket.getBoundingClientRect();
    const cx = a.left + a.width / 2;
    const cy = a.top + a.height / 2;
    return cx > b.left && cx < b.right && cy > b.top && cy < b.bottom;
}

function collect(apple) {
    apple.remove();
    collected++;
    updateCount();
    addToPile();

    if (collected >= total && !finished) {
        finished = true;
        basket.classList.add('ready');
        doneBanner.classList.remove('hidden');
        setTimeout(() => post('done'), 800);
    }
}

function makeApple(spot) {
    const apple = document.createElement('div');
    apple.className = 'apple';
    apple.appendChild(appleSvg());
    const home = { left: spot.x - APPLE_W / 2, top: spot.y - APPLE_H / 2 };
    apple.style.left = `${home.left}px`;
    apple.style.top = `${home.top}px`;

    let offsetX = 0;
    let offsetY = 0;

    apple.addEventListener('pointerdown', (e) => {
        if (finished) return;
        e.preventDefault();
        apple.setPointerCapture(e.pointerId);
        apple.classList.remove('returning');
        apple.classList.add('dragging');
        const rect = apple.getBoundingClientRect();
        offsetX = e.clientX - rect.left;
        offsetY = e.clientY - rect.top;
    });

    apple.addEventListener('pointermove', (e) => {
        if (!apple.classList.contains('dragging')) return;
        const box = field.getBoundingClientRect();
        const left = Math.min(Math.max(e.clientX - box.left - offsetX, 0), box.width - APPLE_W);
        const top = Math.min(Math.max(e.clientY - box.top - offsetY, 0), box.height - APPLE_H);
        apple.style.left = `${left}px`;
        apple.style.top = `${top}px`;
    });

    const release = () => {
        if (!apple.classList.contains('dragging')) return;
        apple.classList.remove('dragging');
        if (isOverBasket(apple)) {
            collect(apple);
        } else {
            apple.classList.add('returning');
            apple.style.left = `${home.left}px`;
            apple.style.top = `${home.top}px`;
        }
    };
    apple.addEventListener('pointerup', release);
    apple.addEventListener('pointercancel', release);

    applesLayer.appendChild(apple);
}

function open(apples) {
    drawTree();
    total = Math.max(1, Math.floor(Number(apples) || 1));
    collected = 0;
    finished = false;
    applesLayer.replaceChildren();
    pile.replaceChildren();
    basket.classList.remove('ready');
    doneBanner.classList.add('hidden');
    updateCount();
    randomSpots(total).forEach(makeApple);
    total = applesLayer.children.length;
    updateCount();
    game.classList.remove('hidden');
}

function close() {
    game.classList.add('hidden');
    applesLayer.replaceChildren();
    pile.replaceChildren();
}

window.addEventListener('message', (e) => {
    const data = e.data || {};
    if (data.action === 'open') open(data.apples);
    if (data.action === 'close') close();
});

document.getElementById('close').addEventListener('click', () => post('close'));

document.addEventListener('keydown', (e) => {
    if (e.key === 'Escape' && !game.classList.contains('hidden') && !finished) post('close');
});

// Mở thẳng file trong trình duyệt để xem thử
if (!inGame) open(5);
