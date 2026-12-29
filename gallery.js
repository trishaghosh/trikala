// A classic script allows double-clicking index.html without a local server.
(() => {
  const works = window.trikala;
  const journals = works.filter(work => work.journal?.length);
  const asset = (work, name) => 'images/' + work.id + '/' + (name || 'cover.jpg');
  const page = work => 'vessel.html?work=' + encodeURIComponent(work.id);

  function add(parent, tag, text) {
    const el = document.createElement(tag);
    if (text) el.textContent = text;
    parent.append(el);
    return el;
  }

  function image(parent, work, name, alt) {
    const img = add(parent, 'img');
    img.alt = alt;
    img.src = asset(work, name);
    return img;
  }

  function link(parent, href, label) {
    const a = add(parent, 'a', label);
    a.href = href;
    a.className = 'link';
    return a;
  }

  const journalLink = document.querySelector('nav a[href*="#journal"]');
  if (journals.length) journalLink.href = page(journals[0]) + '#journal';
  else journalLink.hidden = true;

  const grid = document.getElementById('works');
  if (grid) {
    // Local ISO capture dates sort lexically. Preserve catalogue order for ties.
    const newestFirst = [...works].sort((a, b) =>
      (b.takenAt || '').localeCompare(a.takenAt || '')
    );
    newestFirst.forEach((work, index) => {
      const hasJournal = work.journal?.length;
      const a = add(grid, 'a');
      a.href = hasJournal ? page(work) : asset(work, work.cover);
      a.className = work.layout || '';
      if (hasJournal) a.classList.add('has-journal');
      const img = image(a, work, work.cover, work.alt);
      if (index >= 4) img.loading = 'lazy';
      if (work.position) img.style.objectPosition = work.position;
      add(a, 'span', work.title + (hasJournal ? '　↗' : ''));
    });
    return;
  }

  const main = document.querySelector('main');
  const id = new URLSearchParams(location.search).get('work') || 'blue-rim';
  const work = journals.find(item => item.id === id);
  if (!work) {
    add(main, 'p', 'This study is unavailable.');
    link(main, 'index.html#works', '←　Selected works');
    return;
  }

  document.title = 'trikalā · ' + work.title;
  journalLink.href = page(work) + '#journal';
  const spread = add(main, 'section');
  spread.className = 'spread';
  image(spread, work, work.illustration || work.cover, work.illustrationAlt || work.alt);
  const intro = add(spread, 'div');
  add(intro, 'small', work.study || 'Studio study');
  add(intro, 'h1', work.title);
  if (work.description) add(intro, 'p', work.description);
  if (work.facts) {
    const list = add(intro, 'dl');
    for (const [label, value] of Object.entries(work.facts)) {
      add(list, 'dt', label);
      add(list, 'dd', value);
    }
  }
  link(intro, '#journal', 'Read the journal　↓');

  work.journal.forEach((entry, index) => {
    const section = add(main, 'section');
    section.id = index ? 'journal-' + (index + 1) : 'journal';
    add(section, 'small', 'Studio journal　 /　 ' + (entry.date || String(index + 1).padStart(2, '0')));
    add(section, 'h2', entry.title);
    const pair = add(section, 'div');
    if (entry.photo) {
      pair.className = 'pair';
      image(pair, work, entry.photo, entry.alt || work.alt);
    }
    const notes = add(pair, 'div');
    if (entry.detail) {
      const detail = add(notes, 'div');
      detail.className = 'detail';
      detail.style.backgroundImage = 'url("' + asset(work, entry.detail) + '")';
    }
    for (const paragraph of entry.text.split('\n\n')) add(notes, 'p', paragraph);
    if (entry.next) {
      const p = add(notes, 'p');
      add(p, 'em', 'For the next study');
      p.append(' — ' + entry.next);
    }
    if (index === work.journal.length - 1) link(notes, 'index.html#works', '←　Selected works');
  });

  if (journals.length > 1) {
    const more = add(main, 'section');
    add(more, 'small', 'More from the journal');
    for (const other of journals) {
      if (other !== work) link(add(more, 'p'), page(other), other.title + '　↗');
    }
  }
})();
