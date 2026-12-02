'use strict';

const inGame = typeof window.GetParentResourceName === 'function';
const game = document.getElementById('game');
const foliage = document.getElementById('foliage');
const applesLayer = document.getElementById('apples');
const basket = document.getElementById('basket');
const pile = document.getElementById('pile');
const countLabel = document.getElementById('count');
const doneBanner = document.getElementById('done');

const APPLE_IMG = 'apple_photo.png';

let total = 0;
let collected = 0;
let finished = false;
let basketDrawn = false;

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

function appleImg() {
    const img = document.createElement('img');
    img.src = APPLE_IMG;
    img.alt = '';
    img.draggable = false;
    return img;
}

function shuffle(list) {
    for (let i = list.length - 1; i > 0; i--) {
        const j = Math.floor(Math.random() * (i + 1));
        [list[i], list[j]] = [list[j], list[i]];
    }
    return list;
}

// Chọn điểm treo táo trong đám lá, các quả cách nhau đủ xa
function pickSpots(candidates, n, minGap) {
    const spots = [];
    for (const p of shuffle(candidates.slice())) {
        if (spots.every((s) => Math.hypot(s.x - p.x, s.y - p.y) > minGap)) spots.push(p);
        if (spots.length >= n) break;
    }
    return spots;
}

function updateCount() {
    countLabel.textContent = `${collected} / ${total}`;
}

// Thêm một quả vào lòng rổ (tọa độ theo khung 600 x 400 của rổ)
function addToPile() {
    const { cx, cy, rx } = window.Scene.RIM;
    const i = collected - 1;
    const row = Math.floor(i / 6);
    const col = i % 6;
    // Quả nằm thấp trong lòng rổ, viền trước che bớt phần dưới
    const x = cx - rx * 0.6 + col * rx * 0.23 + (row % 2) * rx * 0.11 + (Math.random() - 0.5) * 14;
    const y = cy + 4 - row * 18 + (Math.random() - 0.5) * 8;
    const img = appleImg();
    img.style.left = `${(x / 600) * 100 - 6.5}%`;
    img.style.top = `${(y / 400) * 100}%`;
    img.style.zIndex = String(100 - row);
    pile.appendChild(img);
}

function isOverBasket(el) {
    const a = el.getBoundingClientRect();
    const b = basket.getBoundingClientRect();
    const cx = a.left + a.width / 2;
    const cy = a.top + a.height / 2;
    return cx > b.left + b.width * 0.05 && cx < b.right - b.width * 0.05 && cy > b.top && cy < b.bottom;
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
        setTimeout(() => post('done'), 900);
    }
}

function makeApple(spot) {
    const apple = document.createElement('div');
    apple.className = 'apple';
    apple.appendChild(appleImg());
    applesLayer.appendChild(apple);

    const size = apple.getBoundingClientRect();
    const home = { left: spot.x - size.width / 2, top: spot.y - size.height * 0.2 };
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
        const left = Math.min(Math.max(e.clientX - offsetX, 0), window.innerWidth - apple.offsetWidth);
        const top = Math.min(Math.max(e.clientY - offsetY, 0), window.innerHeight - apple.offsetHeight);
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
}

function open(apples) {
    total = Math.max(1, Math.floor(Number(apples) || 1));
    collected = 0;
    finished = false;
    applesLayer.replaceChildren();
    pile.replaceChildren();
    basket.classList.remove('ready');
    doneBanner.classList.add('hidden');
    game.classList.remove('hidden');

    if (!basketDrawn) {
        window.Scene.drawBasket(document.getElementById('basket-back'), document.getElementById('basket-front'));
        basketDrawn = true;
    }
    const spots = window.Scene.drawFoliage(foliage);
    // Cây sai quả thì xếp sát nhau hơn cho đủ chỗ
    let gap = Math.min(window.innerWidth, window.innerHeight) * 0.11;
    let chosen = pickSpots(spots, total, gap);
    while (chosen.length < total && gap > 20) {
        gap *= 0.85;
        chosen = pickSpots(spots, total, gap);
    }
    chosen.forEach(makeApple);
    total = applesLayer.children.length;
    updateCount();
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

document.addEventListener('keydown', (e) => {
    if (e.key === 'Escape' && !game.classList.contains('hidden') && !finished) post('close');
});

// Mở thẳng file trong trình duyệt để xem thử
if (!inGame) open(6);
