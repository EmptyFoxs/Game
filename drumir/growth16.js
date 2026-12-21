'use strict';
// Thresholds and milestones from the release's progression/growth.gd and panel.gd.
(() => {
  const {xp,limit,milestones} = {
  "limit": 100,
  "milestones": [
    [
      "Стойкость",
      "+12 здоровья"
    ],
    [
      "Средоточие",
      "+8 маны"
    ],
    [
      "Точный удар",
      "+4% к урону"
    ],
    [
      "Закалка",
      "+2% к защите"
    ],
    [
      "Второе сердце",
      "+24 здоровья"
    ],
    [
      "Глубокий источник",
      "+16 маны"
    ],
    [
      "Стальная воля",
      "+6% к урону"
    ],
    [
      "Несокрушимость",
      "+3% к защите"
    ],
    [
      "Сила Друмира",
      "+36 здоровья"
    ],
    [
      "Вершина",
      "+10% к урону и +2% к защите"
    ]
  ],
  "xp": [
    0,
    100,
    200,
    400,
    610,
    830,
    1060,
    1300,
    1550,
    1810,
    2080,
    2353,
    2629,
    2908,
    3190,
    3475,
    3763,
    4054,
    4348,
    4645,
    4945,
    5248,
    5554,
    5863,
    6175,
    6490,
    6808,
    7129,
    7453,
    7780,
    8110,
    8443,
    8779,
    9118,
    9460,
    9805,
    10153,
    10504,
    10858,
    11215,
    11575,
    11938,
    12304,
    12673,
    13045,
    13420,
    13798,
    14179,
    14563,
    14950,
    15340,
    15733,
    16129,
    16528,
    16930,
    17335,
    17743,
    18154,
    18568,
    18985,
    19405,
    19828,
    20254,
    20683,
    21115,
    21550,
    21988,
    22429,
    22873,
    23320,
    23770,
    24223,
    24679,
    25138,
    25600,
    26065,
    26533,
    27004,
    27478,
    27955,
    28435,
    28918,
    29404,
    29893,
    30385,
    30880,
    31378,
    31879,
    32383,
    32890,
    33400,
    33913,
    34429,
    34948,
    35470,
    35995,
    36523,
    37054,
    37588,
    38125,
    39625,
    41125,
    42625,
    44125,
    45625,
    47125,
    48625,
    50125,
    51625,
    53125,
    54625,
    56125,
    57625,
    59125,
    60625,
    62125,
    63625,
    65125,
    66625,
    68125
  ]
};
  const area = document.getElementById('progression');
  const slider = document.getElementById('path-range');
  const output = document.getElementById('path-xp');
  const rank = document.getElementById('path-rank');
  const benefit = document.getElementById('path-gift');
  const xpFormat = new Intl.NumberFormat('ru-RU');
  const shortcuts = area.querySelectorAll('[data-level]');
  function update() {
    const level = slider.valueAsNumber;
    const total = xp[level-1];
    const text = level<=limit ? 'Уровень '+level : 'Мастерство · ранг '+(level-limit);
    rank.textContent = text;
    slider.setAttribute('aria-valuetext',text);
    const next = level===xp.length ? 'Все ранги открыты' : level>=limit ? 'До следующего ранга' : 'До следующего уровня';
    output.textContent = xpFormat.format(total)+' опыта всего · '+next+(level===xp.length?'':' ещё '+xpFormat.format(xp[level]-total));
    if(level<=limit) {
      const i = Math.ceil(level/10)-1;
      benefit.textContent = 'Ур. '+((i+1)*10)+' · '+milestones[i][0]+' · '+milestones[i][1];
    } else {
      const n = level-limit;
      benefit.textContent = 'За мастерство · +'+n*5+' здоровья и +'+n*2+' маны';
    }
    shortcuts.forEach(button => button.setAttribute('aria-pressed',button.dataset.level===slider.value));
  }
  slider.max=xp.length;
  slider.addEventListener('input',update);
  shortcuts.forEach(button => button.addEventListener('click',() => {
    slider.value=button.dataset.level;
    update();
  }));
  update();
  area.querySelector('.path-calc').hidden=false;
})();
