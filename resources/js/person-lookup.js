(() => {
  const DEBOUNCE_MS = 150;
  const STORAGE_KEY = 'genealogy:person-lookup:filter';

  function readSavedFilter() {
    try {
      return window.sessionStorage.getItem(STORAGE_KEY) ?? '';
    } catch {
      return '';
    }
  }

  function writeSavedFilter(value) {
    try {
      if (value) {
        window.sessionStorage.setItem(STORAGE_KEY, value);
      } else {
        window.sessionStorage.removeItem(STORAGE_KEY);
      }
    } catch {
      // Ignore storage access errors in restricted browsing contexts
    }
  }

  function start() {
    const container = document.querySelector('#splash [data-lookup-kind="person"]');
    if (!container) {
      return;
    }

    const input = container.querySelector('input');
    const listbox = container.querySelector('ul');

    if (!input || !listbox) {
      return;
    }

    let activeIndex = -1;
    let debounceTimer = null;
    let abortController = null;

    const setListOpen = (open) => {
      listbox.hidden = !open;
      if (!open) {
        setActiveIndex(-1);
      }
    };

    const getItems = () => Array.from(listbox.querySelectorAll(':scope > li:has(a[href])'));

    const setActiveIndex = (index) => {
      const items = getItems();
      items.forEach((li) => li.removeAttribute('data-active'));

      if (index < 0 || index >= items.length) {
        activeIndex = -1;
        return;
      }

      activeIndex = index;
      const current = items[activeIndex];
      current.setAttribute('data-active', '');
      current.scrollIntoView({
        block: 'nearest'
      });
    };

    const buildFragmentUrl = (filterValue) => {
      const params = new URLSearchParams({
        filter: filterValue
      });
      return `fragment-populate-persons?${params.toString()}`;
    };

    /* Use HTML parser because host mimetype is XML and would otherwise require a single root element */
    const renderFragmentHtml = (html) => {
      const parser = new DOMParser();
      const parsedDoc = parser.parseFromString(html.trim(), 'text/html');

      const returnedList = parsedDoc.body.querySelector('ul');
      const rawItems = returnedList
        ? Array.from(returnedList.querySelectorAll(':scope > li'))
        : Array.from(parsedDoc.body.querySelectorAll('li'));

      const items = rawItems.map((li) => document.importNode(li, true));
      listbox.replaceChildren(...items);
      setActiveIndex(-1);
    };

    const loadPersons = async (filterValue, { openAfter = true } = {}) => {
      if (abortController) {
        abortController.abort();
      }
      abortController = new AbortController();

      try {
        const response = await fetch(buildFragmentUrl(filterValue), {
          signal: abortController.signal,
          headers: {
            Accept: 'text/html'
          }
        });

        if (!response.ok) {
          throw new Error(`Request failed with status ${response.status}`);
        }

        const html = await response.text();
        renderFragmentHtml(html);

        if (openAfter) {
          setListOpen(true);
        }
      } catch (err) {
        if (err.name === 'AbortError') {
          return;
        }
        console.error('Person lookup fetch failed:', err);
      }
    };

    const scheduleLoad = (filterValue, { openAfter = true } = {}) => {
      window.clearTimeout(debounceTimer);
      debounceTimer = window.setTimeout(() => {
        loadPersons(filterValue, { openAfter });
      }, DEBOUNCE_MS);
    };

    /* Restore saved filter text when returning via Back without opening the dropdown */
    const restoreSavedFilter = () => {
      const saved = readSavedFilter();
      if (saved && !input.value) {
        input.value = saved;
      }
      setListOpen(false);
    };

    restoreSavedFilter();

    window.addEventListener('pageshow', (event) => {
      if (event.persisted) {
        restoreSavedFilter();
      }
    });

    /* Open when focus enters the widget; fetch if listbox is empty or out of sync with input */
    container.addEventListener('focusin', () => {
      if (listbox.children.length === 0) {
        loadPersons(input.value, { openAfter: true });
      } else {
        setListOpen(true);
      }
    });

    /* Close when focus explicitly moves to another element outside the widget */
    container.addEventListener('focusout', (event) => {
      if (event.relatedTarget && !container.contains(event.relatedTarget)) {
        window.clearTimeout(debounceTimer);
        setListOpen(false);
      }
    });

    /* Save filter text and reload list when the textbox value changes */
    input.addEventListener('input', () => {
      writeSavedFilter(input.value);
      scheduleLoad(input.value, { openAfter: true });
    });

    /* Navigate explicitly when clicking a person link inside the dropdown */
    container.addEventListener('click', (event) => {
      const link = event.target.closest('a[href]');
      if (!link || !listbox.contains(link)) {
        return;
      }
      event.preventDefault();
      window.location.assign(link.getAttribute('href'));
    });

    input.addEventListener('keydown', (event) => {
      const items = getItems();

      if (event.key === 'ArrowDown') {
        if (listbox.hidden) {
          event.preventDefault();
          loadPersons(input.value, { openAfter: true });
          return;
        }
        if (items.length > 0) {
          event.preventDefault();
          const next = activeIndex < items.length - 1 ? activeIndex + 1 : 0;
          setActiveIndex(next);
        }
      } else if (event.key === 'ArrowUp') {
        if (!listbox.hidden && items.length > 0) {
          event.preventDefault();
          const prev = activeIndex > 0 ? activeIndex - 1 : items.length - 1;
          setActiveIndex(prev);
        }
      } else if (event.key === 'Enter' && !listbox.hidden && items.length > 0) {
        const targetItem = activeIndex >= 0 ? items[activeIndex] : items[0];
        const link = targetItem?.querySelector('a[href]');
        if (link) {
          event.preventDefault();
          window.location.assign(link.getAttribute('href'));
        }
      } else if (event.key === 'Escape') {
        if (!listbox.hidden) {
          event.preventDefault();
          setListOpen(false);
        }
      }
    });

    /* Close when clicking outside the widget */
    document.addEventListener('click', (event) => {
      if (!container.contains(event.target)) {
        window.clearTimeout(debounceTimer);
        setListOpen(false);
      }
    });
  }

  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', start, {
      once: true
    });
  } else {
    start();
  }
})();