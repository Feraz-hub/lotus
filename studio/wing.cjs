// Draw one articulated wing, including its veins, markings and half of the body.
const { Resvg } = require('../.work/node_modules/@resvg/resvg-js');
const fs = require('fs');
const art = `<svg width="384" height="768" viewBox="0 0 200 400" xmlns="http://www.w3.org/2000/svg">
<defs>
 <radialGradient id="blue" cx=".26" cy=".66" r=".75">
  <stop stop-color="#035538"/><stop offset=".4" stop-color="#83ffac"/><stop offset=".72" stop-color="#0dd765"/><stop offset="1" stop-color="#002413"/>
 </radialGradient>
 <radialGradient id="lower" cx=".26" cy=".27" r=".82">
  <stop stop-color="#043c20"/><stop offset=".47" stop-color="#47fc88"/><stop offset=".86" stop-color="#06b856"/><stop offset="1" stop-color="#041c15"/>
 </radialGradient>
</defs>
<g stroke-linejoin="round" stroke-linecap="round">
 <path d="M4 208 Q47 176 133 195 C173 226 156 272 142 278 Q136 304 115 305 Q99 329 72 322 Q46 337 34 316 C8 309 1 262 4 208Z" fill="#061d12" stroke="#c3ffbb" stroke-width="2"/>
 <path d="M8 211 Q33 199 121 207 C145 230 136 259 119 261 Q114 285 98 282 Q87 303 68 296 Q29 316 16 266Z" fill="url(#lower)"/>
 <path d="M6 218 Q40 255 50 304 M6 213 Q55 254 78 298 M8 210 Q82 238 109 284 M8 211 Q69 221 132 257 M9 214 Q82 218 142 228" fill="none" stroke="#03371c" stroke-width="2.7"/>
 <path d="M4 214 C13 143 86 63 172 51 Q192 48 193 71 C195 98 192 147 183 164 Q188 177 173 193 Q174 207 155 212 Q148 228 127 222 Q56 237 4 214Z" fill="#051b13" stroke="#dcffa1" stroke-width="2.7"/>
 <path d="M7 209 C38 135 86 89 159 72 Q179 87 156 128 Q177 141 148 163 Q167 177 136 188 Q141 199 116 207 Q72 224 7 209Z" fill="url(#blue)"/>
 <path d="M5 207 Q39 150 132 94 M6 210 Q65 160 160 129 M5 211 Q65 184 158 162 M8 212 Q74 199 142 189 M7 211 Q69 220 122 204 M8 208 Q71 131 89 146 Q105 161 8 211" fill="none" stroke="#083b20" stroke-width="2.7"/>
 <path d="M4 212 Q76 110 172 58 M5 210 Q78 220 134 205" stroke="#cbff81" stroke-width="1.6" fill="none"/>
 ${[[181,76,5],[179,98,5],[174,119,4],[169,151,5],[164,172,5],[151,196,5],[127,212,4],[139,245,4],[123,272,5],[106,294,4],[81,307,6],[58,312,4],[36,302,3]].map(([x,y,r])=>`<ellipse fill="#ffefd7" cx="${x}" cy="${y}" rx="${r*.78}" ry="${r}"/>`).join('')}
 <path d="M1 186 Q8 137 43 110" fill="none" stroke="#e5ffb1" stroke-width="2.5"/><circle cx="43" cy="110" r="3" fill="#fff"/>
 <ellipse rx="9" ry="48" cx="0" cy="222" fill="#07190a" stroke="#c9e978" stroke-width="1.6"/><circle cx="0" cy="178" r="9" fill="#0a1a0d"/>
</g></svg>`;
fs.writeFileSync('assets/wing.png',new Resvg(art).render().asPng());
