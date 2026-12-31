import React from 'react';
import {registerRoot, Composition, AbsoluteFill, Audio, Img, OffthreadVideo, Sequence, staticFile, useCurrentFrame, interpolate, Easing, random} from 'remotion';
import '@fontsource/anton/400.css';
import '@fontsource/special-elite/400.css';
import caps from '../audio/captions.json';
import {SHOTS, HITS, END, BLACK, LOOP, Shot} from './shots';
const FPS = 30, W = 1080, H = 1920, RED = '#d81f2a', BONE = '#f4efe4';
const c = {extrapolateLeft: 'clamp', extrapolateRight: 'clamp'} as const;
type Word = {text: string; start: number; end: number; who: string};
const KEY = /^(not|monster|roulette|voice|chain|face|vanish|blizzard|hide|breath|alive|you\?)$/i;

// how many words show together, group after group
const SIZES = [3, 2,2, 2,2,3,2,1, 2,1,1,2,1, 2,1,2,2, 2,1,3, 2,2, 2,2,1, 1,2,2,2,1,2,2];
const spoken = (caps as Word[]).filter((w) => w.who !== 'name' && w.start < 29.6);
let at0 = 0; const groups = SIZES.map((n) => spoken.slice(at0, at0 += n));
if (at0 !== spoken.length) throw new Error(`captions: ${at0} grouped, ${spoken.length} spoken`);
const Captions: React.FC<{t: number}> = ({t}) => {
  const cut = Math.max(...SHOTS.map((s) => s.t).filter((x) => x <= t + .001));
  const i = groups.findIndex((g, k) => (k === 0 || t >= g[0].start - .04) && g[g.length - 1].end > cut + .01 && t < Math.min(g[g.length - 1].end + .4, groups[k + 1] ? groups[k + 1][0].start - .04 : 1e9));
  if (i < 0) return null;
  const friend = groups[i][0].who === 'f';
  return <div style={{position: 'absolute', left: 70, right: 130, top: 1092, textAlign: 'center', fontFamily: 'Anton', fontSize: 132, lineHeight: 1.12, letterSpacing: 1, textTransform: 'uppercase', transform: friend ? 'rotate(-3deg)' : undefined}}>
    {groups[i].map((w, k) => {
      const p = friend ? 1 : interpolate(t, [w.start - .04, w.start + .1], [0, 1], {...c, easing: Easing.out(Easing.cubic)});
      const key = KEY.test(w.text.replace(/[.,!]/g, ''));
      return <span key={k} style={{display: 'inline-block', margin: '0 14px', opacity: p, transform: `scale(${1.22 - .22 * p})`, filter: `blur(${(1 - p) * 12}px)`,
        color: key ? RED : friend ? '#bfe0ff' : BONE, WebkitTextStroke: '10px rgba(0,0,0,.85)', paintOrder: 'stroke fill', textShadow: `0 8px 26px rgba(0,0,0,.9)${key ? ', 0 0 44px rgba(216,31,42,.55)' : ''}`}}>{w.text.replace(/[.,]+$/, '')}</span>;
    })}</div>;
};

// a strip from the case file: every letter is blacked out and uncovered one by one until the end
const NAME = "WHO'S HUNTING YOU?";
const letters = NAME.split('').map((l, i) => ({l, i})).filter((x) => /[A-Z]/.test(x.l)).map((x) => x.i);
const openAt = (i: number) => {const k = letters.indexOf(i); return k < 0 ? 0 : .5 + k * (28.2 - .5) / (letters.length - 1);};
const NameBar: React.FC<{t: number}> = ({t}) => {
  if (t >= BLACK && t < LOOP) return null;
  const loop = t >= LOOP;
  return <div style={{position: 'absolute', left: 96, width: 860, top: 262, height: 132, transform: 'rotate(-1.1deg)', background: 'linear-gradient(180deg,#e9e0c9,#d8ccaf)', boxShadow: '0 14px 40px rgba(0,0,0,.65)', borderRadius: 3}}>
    <AbsoluteFill style={{backgroundImage: `url(${staticFile('grain.png')})`, opacity: .16, mixBlendMode: 'multiply'}}/>
    <div style={{position: 'absolute', left: 26, top: 14, fontFamily: 'Special Elite', fontSize: 28, letterSpacing: 3, color: '#a5141d'}}>NAME OF THIS ROBLOX GAME:</div>
    <div style={{position: 'absolute', left: 26, top: 58, display: 'flex', fontFamily: 'Special Elite', fontSize: 56, lineHeight: '62px', color: '#17130f'}}>
      {NAME.split('').map((l, i) => {
        const at = openAt(i), shown = !loop && t >= at, q = interpolate(t, [at, at + .12], [1, 0], c);
        return <span key={i} style={{position: 'relative', width: l === ' ' ? 24 : l === "'" ? 20 : 48, height: 60, textAlign: 'center'}}>
          {/[A-Z]/.test(l) ? <>{shown && <span style={{display: 'inline-block', transform: `scale(${1 + .5 * q})`, color: q > 0 ? '#a5141d' : undefined}}>{l}</span>}
            {(!shown || q > 0) && <span style={{position: 'absolute', left: 3, right: 3, top: 5, height: 46 * (shown ? q : 1), background: '#15110d'}}/>}</> : l}
        </span>;})}
    </div></div>;
};

const View: React.FC<{s: Shot; dur: number}> = ({s, dur}) => {
  const f = useCurrentFrame(), [z0, z1] = s.zoom ?? [1.03, 1.08], z = z0 + (z1 - z0) * Math.min(1, f / (dur * FPS)), t = s.t + f / FPS;
  if (s.black) return <AbsoluteFill style={{background: '#000'}}/>;
  return <AbsoluteFill style={{background: '#000'}}>
    <OffthreadVideo muted playbackRate={s.rate ?? 1} src={staticFile(s.src!)} startFrom={Math.round((s.at ?? 0) * FPS)} style={{width: W, height: H, transform: `translateY(${s.y ?? 0}px) scale(${z})`, filter: `brightness(${s.lift ?? 1}) contrast(1.05)`}}/>
    {s.white && <AbsoluteFill style={{background: '#eef3f8', opacity: interpolate(t, s.white, [0, 1], c)}}/>}
  </AbsoluteFill>;
};
const Title: React.FC<{t: number}> = ({t}) => {
  const ws = (caps as Word[]).filter((w) => w.start > 29.6);
  const show = (k: number) => ws[k] ? interpolate(t, [ws[k].start - .05, ws[k].start + .14], [0, 1], c) : 1;
  const line = (txt: string, k: number, col = BONE) => <span style={{opacity: show(k), filter: `blur(${(1 - show(k)) * 14}px)`, color: col, display: 'inline-block'}}>{txt}</span>;
  return <AbsoluteFill style={{alignItems: 'center', justifyContent: 'center', transform: `scale(${1 + (t - BLACK) * .018})`}}>
    <div style={{marginTop: -260, marginRight: 60, textAlign: 'center', fontFamily: 'Special Elite', fontSize: 150, lineHeight: 1.08}}>
      {line("WHO'S", 1)}<br/>{line('HUNTING', 2)}<br/>{line('YOU?', 3, RED)}
      <div style={{marginTop: 46, fontSize: 46, letterSpacing: 8, color: BONE, opacity: interpolate(t, [31.5, 31.75], [0, 1], c)}}>PLAY IT ON ROBLOX</div>
    </div></AbsoluteFill>;
};
const Reel: React.FC = () => {
  const f = useCurrentFrame(), t = f / FPS;
  const k = HITS.reduce((a, [h, g]) => a + (t >= h ? g * Math.exp(-(t - h) * 7) : 0), 0);
  const j = (n: string) => (random(n + f) - .5) * 46 * k;
  return <AbsoluteFill style={{background: '#000'}}>
    <AbsoluteFill style={{transform: `translate(${j('x')}px,${j('y')}px) scale(${1 + .07 * k})`}}>
      {SHOTS.map((s, i) => {const to = SHOTS[i + 1]?.t ?? END, a = Math.round(s.t * FPS); return <Sequence key={i} from={a} durationInFrames={Math.round(to * FPS) - a}><View s={s} dur={to - s.t}/></Sequence>;})}
    </AbsoluteFill>
    <AbsoluteFill style={{background: 'radial-gradient(90% 70% at 50% 46%,transparent 55%,rgba(0,0,0,.62))'}}/>
    <AbsoluteFill style={{backgroundImage: `url(${staticFile('grain.png')})`, backgroundPosition: `${Math.floor(random('a' + f) * 512)}px ${Math.floor(random('b' + f) * 512)}px`, opacity: .045, mixBlendMode: 'overlay'}}/>
    {t > 6.5 && t < 7.2 && <AbsoluteFill style={{background: 'radial-gradient(75% 55% at 50% 48%,transparent 20%,rgba(150,0,10,.85))', opacity: interpolate(t, [6.55, 7.1], [0, 1], c)}}/>}
    {t >= BLACK && t < LOOP && <Title t={t}/>}
    <Captions t={t}/><NameBar t={t}/>
    <Audio src={staticFile('mix.wav')}/>
  </AbsoluteFill>;
};
registerRoot(() => <Composition id="Reel" component={Reel} width={W} height={H} fps={FPS} durationInFrames={Math.round(END * FPS)}/>);
