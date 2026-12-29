// ==UserScript==
// @name         NinjaOne Cloud RDP -> Linux (xfreerdp3)
// @namespace    local.ninjaone.rdp.v2
// @version      1.2
// @description  Redirige les liens rdp:// de NinjaOne Cloud RDP vers le handler Linux ninja-rdp:// (xfreerdp3)
// @match        https://*.ninjarmm.com/*
// @match        https://*.ninjaone.com/*
// @match        https://*.rmmservice.eu/*
// @match        https://*.rmmservice.com/*
// @run-at       document-start
// @inject-into  page
// @grant        none
// ==/UserScript==

(() => {
  const nativeOpen = window.open;
  window.open = function (url, ...rest) {
    if (typeof url !== 'string' || !/^rdp:\/\//i.test(url)) {
      return nativeOpen.call(window, url, ...rest);
    }
    try {
      console.info('[NinjaOne RDP] Interception rdp:// -> ninja-rdp://');
      const dec = s => { try { return decodeURIComponent(s); } catch { return s; } };
      const lines = url.slice(6).split('&').map(p => {
        const i = p.indexOf('=');
        return i < 0 ? dec(p) : dec(p.slice(0, i)) + ':' + dec(p.slice(i + 1));
      });
      const rdpText = lines.join('\n') + '\n';
      const bytes = new TextEncoder().encode(rdpText);
      let bin = '';
      for (const b of bytes) bin += String.fromCharCode(b);
      const b64url = btoa(bin).replace(/\+/g, '-').replace(/\//g, '_').replace(/=+$/, '');

      window.location.assign('ninja-rdp://open?data=' + b64url);
    } catch (e) {
      console.error('[NinjaOne RDP] Redirection impossible :', e);
    }
    return null;
  };
  console.info('[NinjaOne RDP] Hook window.open actif');
})();
