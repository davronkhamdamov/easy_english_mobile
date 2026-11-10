import subprocess
import os
from PIL import Image

SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
PROJECT_DIR = os.path.abspath(os.path.join(SCRIPT_DIR, "../.."))

CHROME_PATH = "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"

SVG_MARK_WHITE = '''
<svg viewBox="0 0 512 512" width="100%" height="100%">
  <g fill="#ffffff">
    <rect x="237.67" y="123.21" width="188.33" height="95.85" rx="47.93"/>
    <rect x="237.11" y="292.37" width="188.89" height="96.42" rx="48.21"/>
    <path d="M 141.71 145.97 C 136.55 146.64, 131.27 148.92, 127.27 152.39 C 123.24 155.89, 120.52 160.60, 119.21 165.65 C 116.78 175.00, 119.18 185.52, 125.25 193.29 C 128.82 197.86, 133.66 201.48, 138.46 204.51 C 142.79 207.25, 147.09 209.52, 151.71 211.78 C 160.16 215.91, 169.66 220.03, 179.15 219.58 C 189.25 219.09, 199.34 213.42, 201.86 203.60 C 203.02 199.10, 202.59 193.73, 201.13 189.14 C 199.53 184.08, 196.67 179.96, 193.51 176.10 C 186.68 167.75, 178.43 160.57, 169.02 154.54 C 160.68 149.18, 151.42 144.72, 141.71 145.97 Z"/>
    <path d="M 122.51 227.08 C 116.31 227.69, 110.10 229.32, 104.65 232.36 C 98.29 235.92, 92.98 241.40, 89.89 247.82 C 84.50 259.03, 85.88 273.07, 93.40 282.95 C 97.58 288.45, 103.66 292.65, 110.24 295.18 C 115.84 297.34, 121.82 298.27, 127.82 298.71 C 139.12 299.52, 150.51 298.56, 161.86 296.62 C 175.05 294.36, 188.19 290.79, 195.83 280.42 C 199.54 275.38, 201.96 268.74, 201.36 262.57 C 200.73 256.04, 196.73 250.04, 191.86 245.54 C 182.45 236.83, 169.79 233.73, 157.01 230.86 C 145.60 228.30, 134.09 225.93, 122.51 227.08 Z"/>
    <path d="M 172.13 309.72 C 167.10 310.47, 162.39 312.37, 157.65 314.31 C 152.94 316.23, 148.20 318.18, 143.52 320.48 C 133.21 325.55, 123.18 332.32, 117.67 342.41 C 112.86 351.21, 111.49 362.55, 115.77 371.55 C 120.31 381.11, 131.22 388.02, 141.59 388.69 C 151.77 389.34, 161.43 383.96, 169.98 377.30 C 179.78 369.66, 188.11 360.34, 194.39 350.03 C 197.13 345.52, 199.49 340.83, 200.23 335.81 C 200.93 331.10, 200.21 326.11, 198.03 321.83 C 195.58 317.05, 191.30 313.16, 186.32 311.14 C 181.87 309.34, 176.86 309.02, 172.13 309.72 Z"/>
  </g>
</svg>
'''

SVG_MARK_LIME = SVG_MARK_WHITE.replace('#ffffff', '#7CD327')

# ==========================================
# VARIANT 1: Flagship Obsidian OLED & Lime
# ==========================================
HTML_VARIANT_1 = f'''<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<style>
  * {{ box-sizing: border-box; margin: 0; padding: 0; }}
  body {{
    width: 1024px;
    height: 500px;
    background-color: #0c0d10;
    background-image: 
      radial-gradient(circle at 82% 38%, rgba(124, 211, 39, 0.16) 0%, rgba(12, 13, 16, 0) 55%),
      radial-gradient(circle at 18% 75%, rgba(28, 45, 68, 0.45) 0%, rgba(12, 13, 16, 0) 65%),
      linear-gradient(135deg, #090a0c 0%, #111317 50%, #0d0f12 100%);
    font-family: -apple-system, BlinkMacSystemFont, "SF Pro Display", "Inter", "Segoe UI", Roboto, sans-serif;
    color: #ffffff;
    overflow: hidden;
    position: relative;
    display: flex;
    align-items: center;
    justify-content: space-between;
    padding: 0 56px;
    -webkit-font-smoothing: antialiased;
  }}
  .grid-pattern {{
    position: absolute;
    inset: 0;
    background-size: 32px 32px;
    background-image: 
      linear-gradient(to right, rgba(255, 255, 255, 0.02) 1px, transparent 1px),
      linear-gradient(to bottom, rgba(255, 255, 255, 0.02) 1px, transparent 1px);
    pointer-events: none;
    mask-image: radial-gradient(circle at 50% 50%, black 40%, transparent 90%);
  }}
  .left-content {{
    width: 530px;
    z-index: 10;
    display: flex;
    flex-direction: column;
    justify-content: center;
  }}
  .brand-badge {{
    display: inline-flex;
    align-items: center;
    gap: 12px;
    background: rgba(255, 255, 255, 0.05);
    border: 1px solid rgba(255, 255, 255, 0.1);
    backdrop-filter: blur(12px);
    padding: 6px 16px 6px 8px;
    border-radius: 999px;
    width: fit-content;
    margin-bottom: 24px;
  }}
  .logo-box {{
    width: 32px;
    height: 32px;
    background: #18191d;
    border-radius: 8px;
    display: flex;
    align-items: center;
    justify-content: center;
    border: 1px solid rgba(255, 255, 255, 0.15);
  }}
  .logo-box svg {{ width: 22px; height: 22px; }}
  .brand-title {{
    font-size: 13px;
    font-weight: 700;
    letter-spacing: 1.5px;
    text-transform: uppercase;
    color: #7CD327;
  }}
  .headline {{
    font-size: 46px;
    font-weight: 800;
    line-height: 1.08;
    letter-spacing: -1.2px;
    margin-bottom: 14px;
    color: #ffffff;
  }}
  .headline-gradient {{
    background: linear-gradient(90deg, #7CD327 0%, #B8F272 100%);
    -webkit-background-clip: text;
    -webkit-text-fill-color: transparent;
  }}
  .subtitle {{
    font-size: 16.5px;
    line-height: 1.45;
    color: #9E9EA7;
    margin-bottom: 30px;
    max-width: 470px;
    font-weight: 400;
    letter-spacing: -0.2px;
  }}
  .feature-pills {{ display: flex; gap: 10px; flex-wrap: wrap; }}
  .pill {{
    display: flex;
    align-items: center;
    gap: 8px;
    background: rgba(255, 255, 255, 0.04);
    border: 1px solid rgba(255, 255, 255, 0.08);
    padding: 9px 15px;
    border-radius: 12px;
    font-size: 13.5px;
    font-weight: 600;
    color: #E2E2E8;
    letter-spacing: -0.1px;
  }}
  .pill-icon {{ font-size: 15px; }}
  .pill-accent {{
    border-color: rgba(124, 211, 39, 0.35);
    background: rgba(124, 211, 39, 0.08);
    color: #B8F272;
  }}
  .right-showcase {{
    position: relative;
    width: 370px;
    height: 480px;
    display: flex;
    align-items: center;
    justify-content: center;
    z-index: 10;
  }}
  .phone-glow {{
    position: absolute;
    width: 280px;
    height: 380px;
    background: radial-gradient(circle, rgba(124, 211, 39, 0.28) 0%, rgba(124, 211, 39, 0) 70%);
    filter: blur(35px);
    z-index: 1;
  }}
  .phone-frame {{
    position: relative;
    width: 252px;
    height: 450px;
    background: #111215;
    border-radius: 40px;
    border: 3.5px solid #28292f;
    box-shadow: 
      0 30px 60px -12px rgba(0, 0, 0, 0.85),
      0 0 0 1px rgba(255, 255, 255, 0.08),
      inset 0 0 0 2px #0a0b0d;
    overflow: hidden;
    display: flex;
    flex-direction: column;
    padding: 14px 16px;
    z-index: 2;
    transform: rotate(2.5deg);
  }}
  .dynamic-island {{
    width: 76px;
    height: 18px;
    background: #000000;
    border-radius: 20px;
    margin: 0 auto 14px;
    border: 1px solid rgba(255, 255, 255, 0.05);
  }}
  .mock-header {{
    display: flex;
    justify-content: space-between;
    align-items: center;
    margin-bottom: 14px;
  }}
  .mock-title {{
    font-size: 11px;
    font-weight: 700;
    text-transform: uppercase;
    letter-spacing: 0.8px;
    color: #7CD327;
  }}
  .mock-tag {{
    font-size: 10px;
    font-weight: 600;
    background: rgba(255, 255, 255, 0.08);
    padding: 3px 7px;
    border-radius: 6px;
    color: #AAAAAF;
  }}
  .mock-topic-card {{
    background: #191a1f;
    border: 1px solid rgba(255, 255, 255, 0.07);
    border-radius: 16px;
    padding: 13px;
    margin-bottom: 12px;
  }}
  .mock-topic-label {{
    font-size: 10px;
    color: #7CD327;
    font-weight: 700;
    margin-bottom: 4px;
  }}
  .mock-topic-text {{
    font-size: 12.5px;
    font-weight: 600;
    line-height: 1.35;
    color: #F1F1F4;
  }}
  .mock-wave-card {{
    background: #191a1f;
    border: 1px solid rgba(255, 255, 255, 0.07);
    border-radius: 16px;
    padding: 14px 12px;
    margin-bottom: 12px;
    display: flex;
    flex-direction: column;
    align-items: center;
  }}
  .wave-bars {{
    display: flex;
    align-items: center;
    gap: 3.5px;
    height: 36px;
    margin-bottom: 8px;
  }}
  .bar {{
    width: 3.5px;
    background: #7CD327;
    border-radius: 3px;
  }}
  .wave-time {{
    font-size: 10.5px;
    font-weight: 600;
    color: #8C8C94;
    letter-spacing: 0.5px;
  }}
  .mock-result-card {{
    background: linear-gradient(135deg, rgba(124, 211, 39, 0.15) 0%, rgba(25, 26, 31, 0.9) 100%);
    border: 1px solid rgba(124, 211, 39, 0.35);
    border-radius: 16px;
    padding: 12px;
    display: flex;
    align-items: center;
    justify-content: space-between;
  }}
  .result-info {{ display: flex; flex-direction: column; }}
  .result-label {{
    font-size: 9.5px;
    font-weight: 700;
    text-transform: uppercase;
    color: #B8F272;
    letter-spacing: 0.5px;
  }}
  .result-desc {{
    font-size: 11px;
    color: #D6D6DC;
    font-weight: 500;
  }}
  .result-score {{
    font-size: 20px;
    font-weight: 800;
    color: #7CD327;
    background: #111215;
    padding: 4px 10px;
    border-radius: 999px;
    border: 1px solid rgba(124, 211, 39, 0.4);
  }}
  .floating-chip {{
    position: absolute;
    left: 8px;
    bottom: 50px;
    background: rgba(18, 19, 23, 0.92);
    border: 1px solid rgba(124, 211, 39, 0.3);
    backdrop-filter: blur(16px);
    border-radius: 14px;
    padding: 10px 14px;
    display: flex;
    align-items: center;
    gap: 10px;
    box-shadow: 0 16px 32px rgba(0,0,0,0.5);
    z-index: 5;
    transform: rotate(-3deg);
  }}
  .chip-icon {{
    width: 28px;
    height: 28px;
    background: rgba(124, 211, 39, 0.18);
    border-radius: 8px;
    display: flex;
    align-items: center;
    justify-content: center;
    font-size: 14px;
  }}
  .chip-title {{ font-size: 12px; font-weight: 700; color: #FFFFFF; }}
  .chip-sub {{ font-size: 10px; color: #7CD327; font-weight: 600; }}
</style>
</head>
<body>
  <div class="grid-pattern"></div>
  <div class="left-content">
    <div class="brand-badge">
      <div class="logo-box">{SVG_MARK_WHITE}</div>
      <span class="brand-title">Easy English</span>
    </div>
    <h1 class="headline">
      Master IELTS<br>
      <span class="headline-gradient">With Smart AI Practice</span>
    </h1>
    <p class="subtitle">
      Personalized speaking evaluation, real-time IELTS scoring, and adaptive daily practice built to get you Band 8.0+.
    </p>
    <div class="feature-pills">
      <div class="pill pill-accent">
        <span class="pill-icon">🎙️</span>
        <span>AI Speaking Coach</span>
      </div>
      <div class="pill">
        <span class="pill-icon">📊</span>
        <span>Instant Band Estimates</span>
      </div>
      <div class="pill">
        <span class="pill-icon">⚡</span>
        <span>Daily Smart Drills</span>
      </div>
    </div>
  </div>

  <div class="right-showcase">
    <div class="phone-glow"></div>
    <div class="phone-frame">
      <div class="dynamic-island"></div>
      <div class="mock-header">
        <span class="mock-title">IELTS Speaking</span>
        <span class="mock-tag">Part 2</span>
      </div>
      <div class="mock-topic-card">
        <div class="mock-topic-label">CUE CARD TOPIC</div>
        <div class="mock-topic-text">Describe a challenging goal you worked hard to achieve.</div>
      </div>
      <div class="mock-wave-card">
        <div class="wave-bars">
          <div class="bar" style="height: 12px;"></div>
          <div class="bar" style="height: 18px;"></div>
          <div class="bar" style="height: 28px;"></div>
          <div class="bar" style="height: 16px;"></div>
          <div class="bar" style="height: 32px;"></div>
          <div class="bar" style="height: 24px;"></div>
          <div class="bar" style="height: 36px;"></div>
          <div class="bar" style="height: 22px;"></div>
          <div class="bar" style="height: 30px;"></div>
          <div class="bar" style="height: 15px;"></div>
          <div class="bar" style="height: 25px;"></div>
          <div class="bar" style="height: 14px;"></div>
          <div class="bar" style="height: 8px;"></div>
        </div>
        <div class="wave-time">01:42 / 02:00 • RECORDING</div>
      </div>
      <div class="mock-result-card">
        <div class="result-info">
          <span class="result-label">Predicted Score</span>
          <span class="result-desc">High Fluency & Range</span>
        </div>
        <div class="result-score">8.5</div>
      </div>
    </div>
    <div class="floating-chip">
      <div class="chip-icon">🎯</div>
      <div>
        <div class="chip-title">Instant Analysis</div>
        <div class="chip-sub">Fluency & Grammar 94%</div>
      </div>
    </div>
  </div>
</body>
</html>'''

# ==========================================
# VARIANT 2: Minimalist Dark Studio (Apple / Clean Style)
# ==========================================
HTML_VARIANT_2 = f'''<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<style>
  * {{ box-sizing: border-box; margin: 0; padding: 0; }}
  body {{
    width: 1024px;
    height: 500px;
    background: radial-gradient(circle at 50% 0%, #1a1d24 0%, #0d0e11 80%);
    font-family: -apple-system, BlinkMacSystemFont, "SF Pro Display", "Inter", "Segoe UI", Roboto, sans-serif;
    color: #ffffff;
    overflow: hidden;
    position: relative;
    display: flex;
    flex-direction: column;
    align-items: center;
    justify-content: center;
    text-align: center;
    padding: 0 40px;
    -webkit-font-smoothing: antialiased;
  }}
  .ambient-light {{
    position: absolute;
    top: -120px;
    width: 600px;
    height: 300px;
    background: radial-gradient(ellipse, rgba(124, 211, 39, 0.22) 0%, rgba(124, 211, 39, 0) 70%);
    filter: blur(40px);
    pointer-events: none;
  }}
  .brand-row {{
    display: flex;
    align-items: center;
    gap: 14px;
    margin-bottom: 20px;
    z-index: 2;
  }}
  .logo-box {{
    width: 44px;
    height: 44px;
    background: #16171b;
    border-radius: 12px;
    display: flex;
    align-items: center;
    justify-content: center;
    border: 1px solid rgba(255, 255, 255, 0.15);
    box-shadow: 0 8px 24px rgba(0, 0, 0, 0.4);
  }}
  .logo-box svg {{ width: 28px; height: 28px; }}
  .brand-title {{
    font-size: 24px;
    font-weight: 700;
    letter-spacing: -0.5px;
    color: #ffffff;
  }}
  .brand-sub {{
    font-size: 13px;
    font-weight: 600;
    color: #7CD327;
    letter-spacing: 1px;
    text-transform: uppercase;
    background: rgba(124, 211, 39, 0.1);
    padding: 4px 10px;
    border-radius: 999px;
    border: 1px solid rgba(124, 211, 39, 0.25);
  }}
  .headline {{
    font-size: 44px;
    font-weight: 800;
    line-height: 1.15;
    letter-spacing: -1.2px;
    max-width: 720px;
    margin-bottom: 14px;
    z-index: 2;
  }}
  .headline span {{
    background: linear-gradient(90deg, #7CD327 0%, #B8F272 100%);
    -webkit-background-clip: text;
    -webkit-text-fill-color: transparent;
  }}
  .tagline {{
    font-size: 17px;
    color: #9E9EA7;
    max-width: 580px;
    line-height: 1.45;
    margin-bottom: 34px;
    z-index: 2;
  }}
  .cards-row {{
    display: flex;
    gap: 16px;
    z-index: 2;
  }}
  .feature-card {{
    background: rgba(25, 27, 33, 0.7);
    border: 1px solid rgba(255, 255, 255, 0.08);
    backdrop-filter: blur(16px);
    border-radius: 16px;
    padding: 16px 22px;
    display: flex;
    align-items: center;
    gap: 14px;
    text-align: left;
    width: 250px;
  }}
  .card-icon {{
    width: 38px;
    height: 38px;
    border-radius: 10px;
    background: rgba(255, 255, 255, 0.05);
    border: 1px solid rgba(255, 255, 255, 0.1);
    display: flex;
    align-items: center;
    justify-content: center;
    font-size: 18px;
    flex-shrink: 0;
  }}
  .card-title {{
    font-size: 13.5px;
    font-weight: 700;
    color: #ffffff;
    margin-bottom: 2px;
  }}
  .card-desc {{
    font-size: 11px;
    color: #8C8C94;
    line-height: 1.3;
  }}
</style>
</head>
<body>
  <div class="ambient-light"></div>
  <div class="brand-row">
    <div class="logo-box">{SVG_MARK_WHITE}</div>
    <span class="brand-title">Easy English</span>
    <span class="brand-sub">IELTS & Practice</span>
  </div>
  <h1 class="headline">Speak Confidently.<br><span>Achieve Band 8.0+</span></h1>
  <p class="tagline">Personalized AI Speaking simulation, interactive vocabulary lab, and real-time pronunciation analytics.</p>
  <div class="cards-row">
    <div class="feature-card">
      <div class="card-icon">🎙️</div>
      <div>
        <div class="card-title">AI Speaking Coach</div>
        <div class="card-desc">Instant fluency & grammar feedback</div>
      </div>
    </div>
    <div class="feature-card" style="border-color: rgba(124, 211, 39, 0.3); background: rgba(124, 211, 39, 0.05);">
      <div class="card-icon" style="background: rgba(124, 211, 39, 0.15); border-color: rgba(124, 211, 39, 0.3);">🎯</div>
      <div>
        <div class="card-title" style="color: #B8F272;">Targeted Mock Exams</div>
        <div class="card-desc">Authentic IELTS criteria scoring</div>
      </div>
    </div>
    <div class="feature-card">
      <div class="card-icon">📚</div>
      <div>
        <div class="card-title">Smart Word Bank</div>
        <div class="card-desc">Sentence builder & daily drills</div>
      </div>
    </div>
  </div>
</body>
</html>'''

# ==========================================
# VARIANT 3: Deep Midnight Blue & Dual Card Focus
# ==========================================
HTML_VARIANT_3 = f'''<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<style>
  * {{ box-sizing: border-box; margin: 0; padding: 0; }}
  body {{
    width: 1024px;
    height: 500px;
    background: #090d16;
    background-image: 
      radial-gradient(circle at 85% 30%, rgba(56, 189, 248, 0.15) 0%, transparent 50%),
      radial-gradient(circle at 75% 70%, rgba(124, 211, 39, 0.15) 0%, transparent 50%),
      linear-gradient(135deg, #060911 0%, #0c1220 50%, #070b14 100%);
    font-family: -apple-system, BlinkMacSystemFont, "SF Pro Display", "Inter", "Segoe UI", Roboto, sans-serif;
    color: #ffffff;
    overflow: hidden;
    position: relative;
    display: flex;
    align-items: center;
    justify-content: space-between;
    padding: 0 54px;
    -webkit-font-smoothing: antialiased;
  }}
  .left-content {{
    width: 510px;
    z-index: 10;
  }}
  .brand-badge {{
    display: inline-flex;
    align-items: center;
    gap: 10px;
    background: rgba(56, 189, 248, 0.08);
    border: 1px solid rgba(56, 189, 248, 0.2);
    padding: 6px 14px 6px 8px;
    border-radius: 999px;
    margin-bottom: 22px;
  }}
  .logo-box {{
    width: 30px;
    height: 30px;
    background: #0f172a;
    border-radius: 8px;
    display: flex;
    align-items: center;
    justify-content: center;
  }}
  .logo-box svg {{ width: 20px; height: 20px; }}
  .brand-title {{
    font-size: 13px;
    font-weight: 700;
    letter-spacing: 1px;
    color: #38BDF8;
    text-transform: uppercase;
  }}
  .headline {{
    font-size: 45px;
    font-weight: 800;
    line-height: 1.1;
    letter-spacing: -1.2px;
    margin-bottom: 14px;
  }}
  .headline-cyan {{
    background: linear-gradient(90deg, #38BDF8 0%, #7CD327 100%);
    -webkit-background-clip: text;
    -webkit-text-fill-color: transparent;
  }}
  .subtitle {{
    font-size: 16.5px;
    color: #94A3B8;
    line-height: 1.45;
    margin-bottom: 28px;
    max-width: 460px;
  }}
  .stats-row {{
    display: flex;
    gap: 18px;
  }}
  .stat-item {{
    display: flex;
    flex-direction: column;
  }}
  .stat-num {{
    font-size: 22px;
    font-weight: 800;
    color: #ffffff;
  }}
  .stat-desc {{
    font-size: 12px;
    color: #64748B;
    font-weight: 500;
  }}
  .right-showcase {{
    width: 390px;
    display: flex;
    flex-direction: column;
    gap: 14px;
    z-index: 10;
  }}
  .ui-card {{
    background: rgba(15, 23, 42, 0.75);
    border: 1px solid rgba(255, 255, 255, 0.1);
    backdrop-filter: blur(20px);
    border-radius: 20px;
    padding: 16px 20px;
    box-shadow: 0 20px 40px rgba(0, 0, 0, 0.4);
  }}
  .card-top {{
    display: flex;
    justify-content: space-between;
    align-items: center;
    margin-bottom: 10px;
  }}
  .card-top-title {{
    font-size: 12px;
    font-weight: 700;
    text-transform: uppercase;
    color: #38BDF8;
    letter-spacing: 0.8px;
  }}
  .card-badge {{
    background: rgba(124, 211, 39, 0.15);
    color: #7CD327;
    font-size: 11px;
    font-weight: 700;
    padding: 3px 9px;
    border-radius: 999px;
    border: 1px solid rgba(124, 211, 39, 0.3);
  }}
  .card-body-text {{
    font-size: 13.5px;
    font-weight: 600;
    color: #F8FAFC;
    line-height: 1.35;
    margin-bottom: 12px;
  }}
  .waveform-mini {{
    display: flex;
    align-items: center;
    gap: 4px;
    height: 24px;
  }}
  .wave-bar {{
    width: 4px;
    background: #38BDF8;
    border-radius: 2px;
  }}
  .progress-bg {{
    width: 100%;
    height: 6px;
    background: rgba(255, 255, 255, 0.08);
    border-radius: 999px;
    overflow: hidden;
  }}
  .progress-fill {{
    height: 100%;
    width: 88%;
    background: linear-gradient(90deg, #38BDF8, #7CD327);
    border-radius: 999px;
  }}
</style>
</head>
<body>
  <div class="left-content">
    <div class="brand-badge">
      <div class="logo-box">{SVG_MARK_WHITE}</div>
      <span class="brand-title">Easy English</span>
    </div>
    <h1 class="headline">
      Smarter Prep.<br>
      <span class="headline-cyan">Higher IELTS Band.</span>
    </h1>
    <p class="subtitle">
      Full-spectrum IELTS training: AI-driven speaking tests, pronunciation analytics, and personalized practice.
    </p>
    <div class="stats-row">
      <div class="stat-item">
        <span class="stat-num">AI Coach</span>
        <span class="stat-desc">Voice & Accent Analysis</span>
      </div>
      <div class="stat-item" style="border-left: 1px solid rgba(255,255,255,0.1); padding-left: 18px;">
        <span class="stat-num">Band 8.0+</span>
        <span class="stat-desc">Targeted Framework</span>
      </div>
      <div class="stat-item" style="border-left: 1px solid rgba(255,255,255,0.1); padding-left: 18px;">
        <span class="stat-num">Instant</span>
        <span class="stat-desc">Score & Error Review</span>
      </div>
    </div>
  </div>

  <div class="right-showcase">
    <div class="ui-card">
      <div class="card-top">
        <span class="card-top-title">Speaking Simulation</span>
        <span class="card-badge">Live Evaluation</span>
      </div>
      <div class="card-body-text">"Describe an accomplishment that made you proud."</div>
      <div class="waveform-mini">
        <div class="wave-bar" style="height: 10px;"></div>
        <div class="wave-bar" style="height: 18px;"></div>
        <div class="wave-bar" style="height: 24px;"></div>
        <div class="wave-bar" style="height: 14px;"></div>
        <div class="wave-bar" style="height: 22px;"></div>
        <div class="wave-bar" style="height: 20px;"></div>
        <div class="wave-bar" style="height: 12px;"></div>
        <div class="wave-bar" style="height: 16px;"></div>
        <div class="wave-bar" style="height: 24px;"></div>
        <div class="wave-bar" style="height: 18px;"></div>
        <div class="wave-bar" style="height: 10px;"></div>
      </div>
    </div>

    <div class="ui-card" style="border-color: rgba(124, 211, 39, 0.25);">
      <div class="card-top">
        <span class="card-top-title" style="color: #7CD327;">Pronunciation & Fluency</span>
        <span class="card-badge" style="background: rgba(56, 189, 248, 0.15); color: #38BDF8; border-color: rgba(56, 189, 248, 0.3);">92% Accuracy</span>
      </div>
      <div class="card-body-text" style="font-size: 12px; color: #94A3B8; margin-bottom: 8px;">Lexical Resource & Grammatical Precision</div>
      <div class="progress-bg">
        <div class="progress-fill"></div>
      </div>
    </div>
  </div>
</body>
</html>'''

VARIANTS = [
    ("variant_flagship.html", "feature_graphic.png", HTML_VARIANT_1),
    ("variant_minimal.html", "feature_graphic_minimal.png", HTML_VARIANT_2),
    ("variant_blue.html", "feature_graphic_midnight.png", HTML_VARIANT_3),
]

for html_file, png_file, content in VARIANTS:
    html_path = os.path.join(SCRIPT_DIR, html_file)
    with open(html_path, "w", encoding="utf-8") as f:
        f.write(content)

    png_path = os.path.join(SCRIPT_DIR, png_file)
    cmd = [
        CHROME_PATH,
        "--headless",
        "--disable-gpu",
        "--window-size=1024,500",
        f"--screenshot={png_path}",
        f"file://{html_path}"
    ]
    print(f"Generating {png_file}...")
    subprocess.run(cmd, check=True)

    img = Image.open(png_path)
    if img.mode != 'RGB':
        img = img.convert('RGB')
    img.save(png_path, format="PNG", optimize=True)
    print(f"  -> Done! {png_path} ({img.size[0]}x{img.size[1]}, {img.mode}, {os.path.getsize(png_path)/1024:.1f} KB)")

print("\nAll feature graphics generated successfully!")
