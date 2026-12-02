'use strict';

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
