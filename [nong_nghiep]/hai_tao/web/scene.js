'use strict';

// Vẽ cảnh hái táo bằng canvas: tán lá rủ từ góc trên bên trái và rổ mây đan.
// Dùng số ngẫu nhiên có seed nên mỗi lần mở cảnh trông giống nhau.
window.Scene = (function () {
    function seeded(seed) {
        return function () {
            seed |= 0;
            seed = (seed + 0x6d2b79f5) | 0;
            let t = Math.imul(seed ^ (seed >>> 15), 1 | seed);
            t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t;
            return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
        };
    }

    // ---------- Tán lá ----------

    // Một chiếc lá táo: hình bầu dục nhọn, mép răng cưa, gân giữa và gân phụ
    function drawLeaf(ctx, x, y, len, angle, hue, light, rand) {
        const width = len * 0.42;
        const teeth = 9;
        ctx.save();
        ctx.translate(x, y);
        ctx.rotate(angle);

        ctx.beginPath();
        ctx.moveTo(0, 0);
        for (let k = 1; k <= teeth; k++) {
            const t = k / teeth;
            const w = Math.sin(Math.PI * Math.pow(t, 0.85)) * width / 2;
            ctx.lineTo(t * len - len / teeth / 2, -w * 0.9);
            ctx.lineTo(t * len, -w);
        }
        for (let k = teeth; k >= 1; k--) {
            const t = k / teeth;
            const w = Math.sin(Math.PI * Math.pow(t, 0.85)) * width / 2;
            ctx.lineTo(t * len, w);
            ctx.lineTo(t * len - len / teeth / 2, w * 0.9);
        }
        ctx.closePath();

        const grad = ctx.createLinearGradient(0, -width / 2, 0, width / 2);
        grad.addColorStop(0, `hsl(${hue}, 62%, ${light - 8}%)`);
        grad.addColorStop(0.45, `hsl(${hue - 4}, 70%, ${light + 8}%)`);
        grad.addColorStop(1, `hsl(${hue}, 58%, ${light - 12}%)`);
        ctx.fillStyle = grad;
        ctx.fill();

        // Gân lá
        ctx.strokeStyle = `hsla(${hue - 10}, 70%, ${Math.min(85, light + 22)}%, 0.55)`;
        ctx.lineWidth = Math.max(0.6, len / 45);
        ctx.beginPath();
        ctx.moveTo(0, 0);
        ctx.lineTo(len * 0.96, 0);
        for (let k = 1; k <= 4; k++) {
            const t = k / 5;
            const w = Math.sin(Math.PI * t) * width * 0.38;
            ctx.moveTo(t * len, 0);
            ctx.lineTo(t * len + len * 0.12, -w);
            ctx.moveTo(t * len, 0);
            ctx.lineTo(t * len + len * 0.12, w);
        }
        ctx.stroke();

        // Cuống lá
        ctx.strokeStyle = `hsl(${hue - 20}, 40%, 22%)`;
        ctx.lineWidth = Math.max(0.8, len / 30);
        ctx.beginPath();
        ctx.moveTo(0, 0);
        ctx.lineTo(-len * 0.14, rand() * 2 - 1);
        ctx.stroke();
        ctx.restore();
    }

    function drawBranch(ctx, pts, width) {
        ctx.lineCap = 'round';
        ctx.lineJoin = 'round';
        for (let i = 0; i < pts.length - 1; i++) {
            const w = width * (1 - i / pts.length) + 1;
            ctx.strokeStyle = '#1f140c';
            ctx.lineWidth = w;
            ctx.beginPath();
            ctx.moveTo(pts[i].x, pts[i].y);
            ctx.lineTo(pts[i + 1].x, pts[i + 1].y);
            ctx.stroke();
        }
    }

    // Sinh cành dạng ngoằn ngoèo đi từ điểm gốc theo hướng cho trước
    function makeBranch(rand, x, y, angle, length, steps) {
        const pts = [{ x, y }];
        for (let i = 0; i < steps; i++) {
            angle += (rand() - 0.5) * 0.5;
            x += Math.cos(angle) * length / steps;
            y += Math.sin(angle) * length / steps;
            pts.push({ x, y });
        }
        return pts;
    }

    // Trả về danh sách điểm treo táo (nằm giữa đám lá)
    function drawFoliage(canvas) {
        const ratio = Math.min(2, window.devicePixelRatio || 1);
        const W = canvas.clientWidth;
        const H = canvas.clientHeight;
        canvas.width = Math.round(W * ratio);
        canvas.height = Math.round(H * ratio);
        const ctx = canvas.getContext('2d');
        ctx.setTransform(ratio, 0, 0, ratio, 0, 0);
        ctx.clearRect(0, 0, W, H);

        const rand = seeded(1202);
        const s = Math.min(W / 1920, H / 1080) * 1.15;

        // Các cành chính mọc ra từ góc trên bên trái, rủ xuống và sang phải
        const branches = [
            makeBranch(rand, -40, H * 0.04, 0.3, W * 0.46, 14),
            makeBranch(rand, -40, H * 0.28, 0.15, W * 0.4, 12),
            makeBranch(rand, W * 0.12, -30, 1.0, H * 0.5, 12),
            makeBranch(rand, W * 0.3, -30, 1.2, H * 0.42, 10),
            makeBranch(rand, -30, H * 0.45, -0.1, W * 0.22, 8),
        ];
        // Cành phụ tách ra từ cành chính
        const twigs = [];
        branches.forEach((b) => {
            for (let i = 3; i < b.length - 1; i += 2) {
                twigs.push(makeBranch(rand, b[i].x, b[i].y, 0.6 + rand() * 1.4, (60 + rand() * 120) * s * 2, 5));
            }
        });
        const all = branches.concat(twigs);

        // Điểm đặt chùm lá dọc theo các cành
        const clumps = [];
        all.forEach((b) => b.forEach((p, i) => { if (i > 0) clumps.push(p); }));

        function leavesAround(count, darkness, sizeMul) {
            clumps.forEach((p) => {
                for (let i = 0; i < count; i++) {
                    const a = rand() * Math.PI * 2;
                    const r = Math.sqrt(rand()) * 60 * s * 2;
                    const x = p.x + Math.cos(a) * r;
                    const y = p.y + Math.sin(a) * r * 0.9 + 8 * s;
                    if (y > H * 0.78) continue;
                    // Ánh sáng chiếu từ phía trên bên phải xuyên qua lá
                    const lightFactor = Math.max(0, Math.min(1, (x / W) * 0.9 + (1 - y / H) * 0.5));
                    const light = 22 + lightFactor * 30 - darkness + rand() * 8;
                    const hue = 78 + rand() * 30;
                    const len = (48 + rand() * 40) * s * sizeMul;
                    // Lá rủ xuống: góc chủ yếu hướng xuống dưới
                    const angle = Math.PI / 2 + (rand() - 0.5) * 2.6;
                    drawLeaf(ctx, x, y, len, angle, hue, light, rand);
                }
            });
        }

        leavesAround(6, 16, 1.1);          // lớp sau: tối
        all.forEach((b, i) => drawBranch(ctx, b, i < branches.length ? 14 * s * 2 : 5 * s * 2));
        leavesAround(5, 4, 1.0);           // lớp giữa
        leavesAround(3, -6, 0.95);         // lớp trước: sáng

        // Điểm treo táo: chọn ngẫu nhiên trong các chùm lá, tránh mép màn hình
        return clumps.filter((p) => p.x > W * 0.05 && p.x < W * 0.52 && p.y > H * 0.08 && p.y < H * 0.62);
    }

    // ---------- Rổ mây ----------

    // Một sợi mây ngắn: viên dài bo tròn, sáng ở giữa
    function strand(ctx, x, y, len, thick, angle, light) {
        ctx.save();
        ctx.translate(x, y);
        ctx.rotate(angle);
        const g = ctx.createLinearGradient(0, -thick / 2, 0, thick / 2);
        g.addColorStop(0, `hsl(26, 45%, ${light * 0.55}%)`);
        g.addColorStop(0.4, `hsl(30, 50%, ${light * 1.15}%)`);
        g.addColorStop(1, `hsl(24, 45%, ${light * 0.45}%)`);
        ctx.fillStyle = g;
        ctx.beginPath();
        ctx.ellipse(0, 0, len / 2, thick / 2, 0, 0, Math.PI * 2);
        ctx.fill();
        ctx.restore();
    }

    // Dây mây xoắn chạy theo một đường (mảng điểm)
    function rope(ctx, pts, thick, baseLight) {
        for (let i = 0; i < pts.length - 1; i++) {
            const a = Math.atan2(pts[i + 1].y - pts[i].y, pts[i + 1].x - pts[i].x);
            strand(ctx, pts[i].x, pts[i].y, thick * 1.5, thick * 0.62, a + 0.75, baseLight + Math.sin(i * 1.7) * 4);
        }
    }

    function ellipsePoints(cx, cy, rx, ry, from, to, step) {
        const pts = [];
        const n = Math.ceil(Math.abs(to - from) * Math.max(rx, ry) / step);
        for (let i = 0; i <= n; i++) {
            const t = from + (to - from) * i / n;
            pts.push({ x: cx + Math.cos(t) * rx, y: cy + Math.sin(t) * ry });
        }
        return pts;
    }

    function bezierPoints(p0, p1, p2, p3, step) {
        const pts = [];
        const n = Math.ceil((Math.hypot(p3.x - p0.x, p3.y - p0.y) * 1.6) / step);
        for (let i = 0; i <= n; i++) {
            const t = i / n;
            const u = 1 - t;
            pts.push({
                x: u * u * u * p0.x + 3 * u * u * t * p1.x + 3 * u * t * t * p2.x + t * t * t * p3.x,
                y: u * u * u * p0.y + 3 * u * u * t * p1.y + 3 * u * t * t * p2.y + t * t * t * p3.y,
            });
        }
        return pts;
    }

    // Kích thước logic 600 x 400. Miệng rổ: elip tâm (300,150) bán kính 268 x 64
    const RIM = { cx: 300, cy: 150, rx: 268, ry: 64 };

    function drawBasket(back, front) {
        const ratio = 2;
        [back, front].forEach((c) => {
            c.width = 600 * ratio;
            c.height = 400 * ratio;
            c.getContext('2d').setTransform(ratio, 0, 0, ratio, 0, 0);
        });
        const b = back.getContext('2d');
        const f = front.getContext('2d');

        // Bóng dưới đáy rổ
        const sh = b.createRadialGradient(300, 385, 20, 300, 385, 260);
        sh.addColorStop(0, 'rgba(0,0,0,0.55)');
        sh.addColorStop(1, 'rgba(0,0,0,0)');
        b.fillStyle = sh;
        b.fillRect(0, 300, 600, 100);

        // Quai phía sau (một phần khuất sau miệng rổ)
        rope(b, bezierPoints({ x: 395, y: 118 }, { x: 410, y: 8 }, { x: 540, y: -6 }, { x: 556, y: 128 }, 7), 15, 42);
        rope(b, bezierPoints({ x: 44, y: 150 }, { x: 40, y: 60 }, { x: 120, y: 40 }, { x: 160, y: 104 }, 7), 15, 40);

        // Lòng rổ tối
        const inner = b.createLinearGradient(0, RIM.cy - RIM.ry, 0, RIM.cy + RIM.ry);
        inner.addColorStop(0, '#2a170a');
        inner.addColorStop(1, '#5a3418');
        b.fillStyle = inner;
        b.beginPath();
        b.ellipse(RIM.cx, RIM.cy, RIM.rx, RIM.ry, 0, 0, Math.PI * 2);
        b.fill();

        // Vân đan bên trong (thành sau)
        b.save();
        b.beginPath();
        b.ellipse(RIM.cx, RIM.cy, RIM.rx, RIM.ry, 0, Math.PI, Math.PI * 2);
        b.lineTo(RIM.cx + RIM.rx, RIM.cy);
        b.clip();
        for (let row = 0; row < 5; row++) {
            const pts = ellipsePoints(RIM.cx, RIM.cy + 12 + row * 11, RIM.rx - 10 - row * 6, RIM.ry - 14 - row * 3, Math.PI, Math.PI * 2, 16);
            pts.forEach((p, i) => strand(b, p.x, p.y, 22, 9, (row % 2 ? 0.4 : -0.4) + Math.cos(i), 22 + row * 2));
        }
        b.restore();

        // Miệng rổ phía sau
        rope(b, ellipsePoints(RIM.cx, RIM.cy, RIM.rx, RIM.ry, Math.PI, Math.PI * 2, 8), 18, 44);

        // Thân rổ: giữa mép trước của miệng và đáy
        f.save();
        f.beginPath();
        f.moveTo(RIM.cx + RIM.rx, RIM.cy);
        f.quadraticCurveTo(555, 320, 470, 372);
        f.ellipse(300, 372, 170, 26, 0, 0, Math.PI);
        f.quadraticCurveTo(45, 320, RIM.cx - RIM.rx, RIM.cy);
        f.ellipse(RIM.cx, RIM.cy, RIM.rx, RIM.ry, 0, Math.PI, 0, true);
        f.closePath();
        f.fillStyle = '#2b180b';
        f.fill();
        f.clip();

        const rows = 15;
        for (let r = 0; r < rows; r++) {
            const t = r / (rows - 1);
            const cy = RIM.cy + 8 + t * 218;
            const rx = RIM.rx - t * 98;
            const ry = RIM.ry - t * 36;
            const pts = ellipsePoints(RIM.cx, cy, rx, ry, 0.02, Math.PI - 0.02, 15);
            pts.forEach((p, i) => {
                const u = (p.x - RIM.cx) / rx;               // -1..1 ngang thân rổ
                const shade = 1 - 0.55 * u * u - t * 0.25;    // tối dần về hai bên và xuống đáy
                const tangent = Math.atan2(ry * Math.cos(Math.acos(Math.max(-1, Math.min(1, u)))), -rx) || 0;
                const tilt = (r % 2 ? 0.45 : -0.45) + (i % 2 ? 0.05 : -0.05);
                strand(f, p.x, p.y + (i % 2) * 1.5, 24, 15, tilt + tangent * 0.2, 44 * shade + 6);
            });
        }
        // Nan dọc mờ giữa các hàng
        f.strokeStyle = 'rgba(20, 10, 4, 0.35)';
        f.lineWidth = 2;
        for (let k = -6; k <= 6; k++) {
            const u = k / 7;
            f.beginPath();
            f.moveTo(RIM.cx + u * RIM.rx, RIM.cy + Math.sqrt(1 - u * u) * RIM.ry);
            f.lineTo(RIM.cx + u * 172, 372 + Math.sqrt(1 - u * u) * 26);
            f.stroke();
        }
        f.restore();

        // Viền miệng rổ phía trước, dày và xoắn
        rope(f, ellipsePoints(RIM.cx, RIM.cy, RIM.rx, RIM.ry, 0, Math.PI, 7), 22, 50);
        // Đáy rổ
        rope(f, ellipsePoints(300, 372, 170, 26, 0.15, Math.PI - 0.15, 9), 14, 30);
        // Chân quai phía trước, phủ lên viền
        rope(f, bezierPoints({ x: 556, y: 128 }, { x: 560, y: 150 }, { x: 552, y: 170 }, { x: 540, y: 186 }, 6), 15, 46);
        rope(f, bezierPoints({ x: 44, y: 150 }, { x: 40, y: 168 }, { x: 52, y: 186 }, { x: 70, y: 196 }, 6), 15, 44);
    }

    return { drawFoliage, drawBasket, RIM };
})();
