// KdKs-hudinfo NUI
const root = document.getElementById('hudinfo');
const weaponRow = document.getElementById('weapon');
const weaponLabel = document.getElementById('weapon-label');
const weaponAmmo = document.getElementById('weapon-ammo');
const zoneName = document.getElementById('zone-name');

let hasAmmo = false;

window.addEventListener('message', (event) => {
    const d = event.data || {};
    switch (d.action) {
        case 'setup':
            root.style.left = `${d.left}vh`;
            root.style.bottom = `${d.bottom}vh`;
            document.documentElement.style.setProperty('--s', d.scale || 1);
            root.classList.remove('hidden');
            break;
        case 'visible':
            root.classList.toggle('fade', !d.show);
            break;
        case 'weapon':
            if (!d.show) {
                weaponRow.classList.add('hidden');
                break;
            }
            weaponLabel.textContent = d.label || '';
            hasAmmo = !!d.hasAmmo;
            weaponAmmo.classList.toggle('hidden', !hasAmmo);
            weaponAmmo.textContent = '';
            weaponRow.classList.remove('hidden');
            break;
        case 'ammo':
            if (!hasAmmo) break;
            weaponAmmo.textContent = `${d.clip}/${d.reserve}`;
            break;
        case 'zone':
            zoneName.textContent = d.name || '';
            break;
    }
});

// tell the client the page is ready -> it sends the setup + current weapon
fetch(`https://${GetParentResourceName()}/ready`, { method: 'POST', body: '{}' }).catch(() => {});
