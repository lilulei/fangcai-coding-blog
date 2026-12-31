<template>
  <span class="agent-mark" :class="{'agent-mark--compact': compact}">
    <span class="agent-mark__orb" aria-hidden="true">
      <svg class="agent-mark__icon" viewBox="0 0 80 80">
        <defs>
          <linearGradient :id="bodyId" x1="8%" y1="12%" x2="92%" y2="88%">
            <stop offset="0%" stop-color="#7c5cff"/>
            <stop offset="55%" stop-color="#5b8cff"/>
            <stop offset="100%" stop-color="#2dd4ff"/>
          </linearGradient>
          <linearGradient :id="faceId" x1="0%" y1="0%" x2="100%" y2="100%">
            <stop offset="0%" stop-color="#f8fbff"/>
            <stop offset="100%" stop-color="#e7f1ff"/>
          </linearGradient>
        </defs>
        <template v-if="kind === 'learn'">
          <path d="M40 10a4.5 4.5 0 0 1 4.5 4.5v4.3a2.2 2.2 0 0 1-2.2 2.2h-4.6a2.2 2.2 0 0 1-2.2-2.2v-4.3A4.5 4.5 0 0 1 40 10z" :fill="`url(#${bodyId})`"/>
          <circle cx="40" cy="9" r="3.8" fill="#8a63ff"/>
          <rect x="17" y="19" width="46" height="38" rx="18" :fill="`url(#${bodyId})`"/>
          <path d="M25 28.5c0-5.25 4.25-9.5 9.5-9.5h11c5.25 0 9.5 4.25 9.5 9.5v14c0 5.25-4.25 9.5-9.5 9.5h-11c-5.25 0-9.5-4.25-9.5-9.5v-14z" :fill="`url(#${faceId})`"/>
          <path d="M29 27.5h22c2.2 0 4 1.8 4 4v2c0-3.31-2.69-6-6-6H31c-3.31 0-6 2.69-6 6v-2c0-2.2 1.8-4 4-4z" fill="rgba(255,255,255,0.48)"/>
          <circle cx="33.5" cy="38" r="4.2" fill="#5468ff"/>
          <circle cx="46.5" cy="38" r="4.2" fill="#5468ff"/>
          <circle cx="34.5" cy="36.8" r="1.25" fill="#ffffff"/>
          <circle cx="47.5" cy="36.8" r="1.25" fill="#ffffff"/>
          <path d="M34 47c1.95 2.15 3.95 3.1 6 3.1s4.05-.95 6-3.1" fill="none" stroke="#5468ff" stroke-linecap="round" stroke-width="3"/>
          <rect x="12.5" y="30" width="6.5" height="16" rx="3.25" fill="#9aa8ff"/>
          <rect x="61" y="30" width="6.5" height="16" rx="3.25" fill="#9aa8ff"/>
          <path d="M30 58h20" stroke="#d7e7ff" stroke-linecap="round" stroke-width="4"/>
          <path d="M25 24c2.6-3.4 6.55-5.4 10.85-5.4h8.3c4.3 0 8.25 2 10.85 5.4" fill="none" stroke="rgba(255,255,255,0.45)" stroke-linecap="round" stroke-width="2.2"/>
        </template>
        <template v-else-if="kind === 'project'">
          <rect x="18" y="16" width="36" height="46" rx="8" :fill="`url(#${bodyId})`"/>
          <rect x="26" y="22" width="36" height="46" rx="8" :fill="`url(#${faceId})`" stroke="#c7d7ff" stroke-width="1.5"/>
          <path d="M34 34h20M34 42h20M34 50h14" stroke="#5468ff" stroke-width="3" stroke-linecap="round"/>
          <circle cx="54" cy="58" r="8" fill="#5b8cff"/>
          <path d="M51 58h6M54 55v6" stroke="#fff" stroke-width="2.2" stroke-linecap="round"/>
        </template>
        <template v-else-if="kind === 'question'">
          <circle cx="40" cy="40" r="24" :fill="`url(#${bodyId})`"/>
          <circle cx="40" cy="40" r="16" :fill="`url(#${faceId})`"/>
          <path d="M34.5 34.5c0-3.4 2.6-6 5.7-6 3.2 0 5.8 2.4 5.8 5.6 0 2.4-1.3 3.7-3.3 5.1-1.6 1.1-2.4 2-2.4 3.8" fill="none" stroke="#5468ff" stroke-width="3.2" stroke-linecap="round"/>
          <circle cx="40.2" cy="49.6" r="2.2" fill="#5468ff"/>
        </template>
        <template v-else-if="kind === 'write'">
          <rect x="20" y="14" width="32" height="48" rx="6" :fill="`url(#${faceId})`" stroke="#c7d7ff" stroke-width="1.5"/>
          <path d="M27 26h18M27 34h18M27 42h12" stroke="#8aa0ff" stroke-width="2.6" stroke-linecap="round"/>
          <path d="M44 50l16-18 6 6-16 18-8 2z" :fill="`url(#${bodyId})`"/>
          <path d="M58 34l4-4 6 6-4 4z" fill="#8a63ff"/>
        </template>
        <template v-else-if="kind === 'review'">
          <rect x="16" y="16" width="36" height="46" rx="7" :fill="`url(#${faceId})`" stroke="#c7d7ff" stroke-width="1.5"/>
          <path d="M24 28h20M24 36h16M24 44h12" stroke="#8aa0ff" stroke-width="2.6" stroke-linecap="round"/>
          <circle cx="52" cy="50" r="14" :fill="`url(#${bodyId})`"/>
          <path d="M46 50.5l4 4 8-9" fill="none" stroke="#fff" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/>
        </template>
        <template v-else>
          <path d="M18 24c0-5 4-9 9-9h26c5 0 9 4 9 9v16c0 5-4 9-9 9H36l-10 9v-9h1c-5 0-9-4-9-9V24z" :fill="`url(#${bodyId})`"/>
          <path d="M28 30h24M28 38h16" stroke="#f8fbff" stroke-width="3.2" stroke-linecap="round"/>
          <circle cx="54" cy="38" r="2.4" fill="#f8fbff"/>
        </template>
      </svg>
      <em class="agent-mark__badge">AI</em>
    </span>
    <span v-if="label" class="agent-mark__name">{{ label }}</span>
  </span>
</template>

<script setup>
defineProps({
  kind: {type: String, default: 'learn'},
  label: {type: String, default: ''},
  compact: {type: Boolean, default: false},
})

let markSeq = 0
const uid = `m${++markSeq}`
const bodyId = `agent-body-${uid}`
const faceId = `agent-face-${uid}`
</script>

<style scoped>
.agent-mark {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 10px;
}

.agent-mark__orb {
  position: relative;
  display: flex;
  align-items: center;
  justify-content: center;
  width: 78px;
  height: 78px;
  border-radius: 50%;
  background:
    radial-gradient(circle at 32% 24%, #fffffff2, #fff6 18%, #fff0 40%),
    linear-gradient(145deg, #f7f2ff, #eef4ff 48%, #e8f4ff);
  box-shadow: 0 16px 30px #374db433;
  border: 1px solid rgba(124, 92, 255, .16);
  isolation: isolate;
}

.agent-mark__orb::after {
  content: "";
  position: absolute;
  inset: -8px;
  border-radius: 50%;
  background: radial-gradient(circle, #7c5cff33, #588eff22 36%, #2dd4ff16 54%, #fff0 74%);
  z-index: -1;
}

.agent-mark__orb::before {
  content: "";
  position: absolute;
  inset: 3px;
  border-radius: 50%;
  border: 1px solid rgba(255, 255, 255, .72);
  pointer-events: none;
}

.agent-mark__icon {
  width: 52px;
  height: 52px;
  display: block;
  filter: drop-shadow(0 6px 12px rgba(10, 22, 70, .14));
}

.agent-mark__badge {
  position: absolute;
  right: -3px;
  top: -4px;
  min-width: 26px;
  height: 24px;
  padding: 0 7px;
  border-radius: 999px;
  background: linear-gradient(135deg, #5b5fff, #2fb5ff);
  color: #fff;
  font-size: 10px;
  font-style: normal;
  font-weight: 700;
  line-height: 24px;
  text-align: center;
  box-shadow: 0 10px 18px #4277ff3d;
  border: 1px solid rgba(255, 255, 255, .75);
}

.agent-mark__name {
  position: relative;
  padding: 8px 12px;
  border-radius: 999px;
  background: #fffffff2;
  box-shadow: 0 12px 26px #3e54b424;
  border: 1px solid rgba(124, 92, 255, .14);
  font-size: 13px;
  line-height: 1.15;
  font-weight: 700;
  letter-spacing: .2px;
  color: #3346a3;
  white-space: nowrap;
}

.agent-mark--compact .agent-mark__orb {
  width: 70px;
  height: 70px;
}

.agent-mark--compact .agent-mark__icon {
  width: 48px;
  height: 48px;
}

.agent-mark--compact .agent-mark__name {
  font-size: 12px;
}

@media (max-width: 768px) {
  .agent-mark--compact {
    gap: 0;
  }

  .agent-mark--compact .agent-mark__orb {
    width: 46px;
    height: 46px;
  }

  .agent-mark--compact .agent-mark__orb::after {
    inset: -5px;
  }

  .agent-mark--compact .agent-mark__icon {
    width: 30px;
    height: 30px;
  }

  .agent-mark--compact .agent-mark__badge {
    min-width: 18px;
    height: 18px;
    padding: 0 5px;
    font-size: 8px;
    line-height: 18px;
    right: -1px;
    top: -2px;
  }

  .agent-mark--compact .agent-mark__name {
    display: none;
  }
}
</style>
