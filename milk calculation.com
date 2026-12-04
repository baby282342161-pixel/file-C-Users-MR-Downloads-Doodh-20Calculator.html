<!doctype html>
<html lang="ur">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Doodh Calculator</title>
<link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet">
<style>
  :root { --accent: #1F5FAE; }
  * { box-sizing: border-box; }
  body { margin: 0; font-family: 'Inter', system-ui, sans-serif; background: #F3F6FA; color: #14233A; }
  .page { max-width: 1120px; margin: 0 auto; padding: 56px 24px 64px; display: flex; flex-direction: column; gap: 32px; }
  .eyebrow { font-size: 14px; font-weight: 600; letter-spacing: .08em; text-transform: uppercase; color: var(--accent); }
  h1 { margin: 8px 0; font-size: 44px; line-height: 1.1; font-weight: 700; }
  .lead { margin: 0; font-size: 18px; line-height: 1.5; color: #44546A; max-width: 560px; }
  .row { display: flex; flex-wrap: wrap; gap: 24px; align-items: flex-start; }
  .card { flex: 1 1 380px; min-width: 0; border-radius: 20px; padding: 32px; display: flex; flex-direction: column; gap: 20px; }
  .inputs { background: #fff; box-shadow: 0 1px 3px rgba(20,35,58,.08); }
  .inputs h2 { margin: 0; font-size: 20px; font-weight: 600; }
  .grid { display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 16px; }
  .field { display: flex; flex-direction: column; gap: 8px; }
  label { font-size: 15px; font-weight: 500; }
  input { width: 100%; height: 52px; padding: 0 16px; font: inherit; font-size: 18px; border: 1.5px solid #B9C5D6; border-radius: 12px; background: #fff; color: #14233A; }
  input:focus { outline: 3px solid #9CC0F0; }
  button { align-self: flex-start; height: 48px; padding: 0 24px; font: inherit; font-size: 16px; font-weight: 600; color: var(--accent); background: #fff; border: 1.5px solid var(--accent); border-radius: 12px; cursor: pointer; }
  .result { background: var(--accent); color: #fff; gap: 24px; }
  .bill-label { font-size: 16px; font-weight: 500; opacity: .9; }
  .bill { font-size: 56px; line-height: 1.05; font-weight: 700; }
  hr { width: 100%; border: 0; height: 1px; background: rgba(255,255,255,.35); margin: 0; }
  .lines { display: flex; flex-direction: column; gap: 14px; font-size: 17px; }
  .line { display: flex; justify-content: space-between; gap: 16px; }
  .remaining { background: #fff; color: #14233A; border-radius: 14px; padding: 20px; display: flex; justify-content: space-between; align-items: center; gap: 16px; }
  .remaining .label { font-size: 17px; font-weight: 600; }
  .remaining .value { font-size: 28px; font-weight: 700; }
</style>
</head>
<body>
<div class="page">
  <div>
    <div class="eyebrow">Doodh ka hisaab</div>
    <h1>Doodh Calculator</h1>
    <p class="lead">Subah aur shaam ka doodh, rate aur din likhein. Kul bill aur baqaya foran nazar aa jayega.</p>
  </div>

  <div class="row">
    <div class="card inputs">
      <h2>Maloomat likhein</h2>
      <div class="grid">
        <div class="field"><label for="morning">Subah (liter)</label>
          <input id="morning" type="number" inputmode="decimal" min="0" step="0.5" value="5"></div>
        <div class="field"><label for="evening">Shaam (liter)</label>
          <input id="evening" type="number" inputmode="decimal" min="0" step="0.5" value="5"></div>
        <div class="field"><label for="rate">Rate (Rs / liter)</label>
          <input id="rate" type="number" inputmode="decimal" min="0" step="1" value="180"></div>
        <div class="field"><label for="days">Din</label>
          <input id="days" type="number" inputmode="numeric" min="0" step="1" value="30"></div>
      </div>
      <div class="field"><label for="advance">Pehle di gayi raqam / advance (Rs)</label>
        <input id="advance" type="number" inputmode="decimal" min="0" step="100" value="0"></div>
      <button id="reset" type="button">Dobara shuru karein</button>
    </div>

    <div class="card result">
      <div>
        <div class="bill-label">Kul bill</div>
        <div class="bill">Rs <span id="bill">0</span></div>
      </div>
      <hr>
      <div class="lines">
        <div class="line"><span>Rozana doodh</span><strong><span id="daily">0</span> liter</strong></div>
        <div class="line"><span>Rozana raqam</span><strong>Rs <span id="perDay">0</span></strong></div>
        <div class="line"><span>Kul doodh (<span id="daysShown">0</span> din)</span><strong><span id="total">0</span> liter</strong></div>
        <div class="line"><span>Advance</span><strong>Rs <span id="advShown">0</span></strong></div>
      </div>
      <div class="remaining">
        <span class="label" id="remLabel">Baqaya raqam</span>
        <span class="value">Rs <span id="remaining">0</span></span>
      </div>
    </div>
  </div>
</div>

<script>
  const $ = (id) => document.getElementById(id);
  const num = (id) => parseFloat($(id).value) || 0;
  const fmt = (n) => Number(n).toLocaleString('en-US', { maximumFractionDigits: 2 });

  function calculate() {
    const daily = num('morning') + num('evening');
    const days = num('days');
    const rate = num('rate');
    const advance = num('advance');
    const total = daily * days;
    const bill = total * rate;
    const remaining = bill - advance;

    $('daily').textContent = fmt(daily);
    $('perDay').textContent = fmt(daily * rate);
    $('daysShown').textContent = fmt(days);
    $('total').textContent = fmt(total);
    $('bill').textContent = fmt(bill);
    $('advShown').textContent = fmt(advance);
    $('remLabel').textContent = remaining < 0 ? 'Zyada di gayi raqam' : 'Baqaya raqam';
    $('remaining').textContent = fmt(Math.abs(remaining));
  }

  ['morning', 'evening', 'rate', 'days', 'advance'].forEach((id) =>
    $(id).addEventListener('input', calculate));

  $('reset').addEventListener('click', () => {
    ['morning', 'evening', 'rate', 'advance'].forEach((id) => ($(id).value = ''));
    $('days').value = 30;
    calculate();
  });

  calculate();
</script>
</body>
</html>
