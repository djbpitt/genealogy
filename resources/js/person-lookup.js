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

    /*
     * Widget state contract (all transient state lives here):
     * - activeIndex:   index into getItems() (selectable rows only), or -1 if none
     * - loadedFilter:  filter string that produced the current <ul> contents, or null
     * - debounceTimer: pending input-driven fetch timer ID, or null
     * - abortController: in-flight fetch controller so stale responses are cancelled
     * - lastPointerX/Y: last observed pointer coords, used to ignore scroll-induced moves
     */
    const state = {
      activeIndex: -1,
      loadedFilter: null,
      debounceTimer: null,
      abortController: null,
      lastPointerX: null,
      lastPointerY: null
    };

    const setListOpen = (open) => {
      listbox.hidden = !open;
      if (!open) {
        setActiveIndex(-1, { scroll: false });
      }
    };

    /* Exclude status rows (e.g., [No results found]) so keyboard/pointer state never marks them active */
    const getItems = () => Array.from(listbox.querySelectorAll(':scope > li:has(a[href])'));

    /* Boolean data-active="" signals roving selection while DOM focus stays on <input> */
    const setActiveIndex = (index, { scroll = true } = {}) => {
      const items = getItems();
      items.forEach((li) => li.removeAttribute('data-active'));

      if (index < 0 || index >= items.length) {
        state.activeIndex = -1;
        return;
      }

      state.activeIndex = index;
      const current = items[state.activeIndex];
      current.setAttribute('data-active', '');
      if (scroll) {
        current.scrollIntoView({
          block: 'nearest'
        });
      }
    };

    const resetListbox = () => {
      state.loadedFilter = null;
      listbox.replaceChildren();
      setListOpen(false);
    };

    const buildFragmentUrl = (filterValue) => {
      const params = new URLSearchParams({
        filter: filterValue
      });
      return `fragment-populate-persons?${params.toString()}`;
    };

    /* Host document is XHTML (application/xhtml+xml), so parse HTML fragments via text/html */
    const renderFragmentHtml = (html) => {
      const parser = new DOMParser();
      const parsedDoc = parser.parseFromString(html.trim(), 'text/html');

      const returnedList = parsedDoc.body.querySelector('ul');
      const rawItems = returnedList
        ? Array.from(returnedList.querySelectorAll(':scope > li'))
        : Array.from(parsedDoc.body.querySelectorAll('li'));

      const items = rawItems.map((li) => document.importNode(li, true));
      listbox.replaceChildren(...items);
      setActiveIndex(-1, { scroll: false });
    };

    const loadPersons = async (filterValue, { openAfter = true } = {}) => {
      if (state.abortController) {
        state.abortController.abort();
      }
      state.abortController = new AbortController();

      try {
        const response = await fetch(buildFragmentUrl(filterValue), {
          signal: state.abortController.signal,
          headers: {
            Accept: 'text/html'
          }
        });

        if (!response.ok) {
          throw new Error(`Request failed with status ${response.status}`);
        }

        const html = await response.text();
        renderFragmentHtml(html);
        state.loadedFilter = filterValue;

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
      window.clearTimeout(state.debounceTimer);
      state.debounceTimer = window.setTimeout(() => {
        loadPersons(filterValue, { openAfter });
      }, DEBOUNCE_MS);
    };

    /* On Back/bfcache restore, keep any user-typed value, then re-fetch if non-empty */
    const restoreSavedFilter = () => {
      const saved = readSavedFilter();
      if (saved && !input.value) {
        input.value = saved;
      }

      if (input.value) {
        state.loadedFilter = null;
        loadPersons(input.value, { openAfter: true });
      } else {
        resetListbox();
      }
    };

    restoreSavedFilter();

    window.addEventListener('pageshow', (event) => {
      if (event.persisted) {
        restoreSavedFilter();
      }
    });

    /* Unified cursor: pointer movement takes ownership of data-active without fighting scrollIntoView */
    listbox.addEventListener('pointermove', (event) => {
      if (event.clientX === state.lastPointerX && event.clientY === state.lastPointerY) {
        return;
      }
      state.lastPointerX = event.clientX;
      state.lastPointerY = event.clientY;

      const item = event.target.closest('li');
      if (!item || !listbox.contains(item) || !item.querySelector('a[href]')) {
        return;
      }

      const items = getItems();
      const index = items.indexOf(item);
      if (index !== -1 && index !== state.activeIndex) {
        setActiveIndex(index, { scroll: false });
      }
    });

    listbox.addEventListener('mouseleave', () => {
      setActiveIndex(-1, { scroll: false });
    });

    /* Re-fetch on focus if empty or stale relative to input.value (e.g., after navigation) */
    container.addEventListener('focusin', () => {
      if (listbox.children.length === 0 || state.loadedFilter !== input.value) {
        loadPersons(input.value, { openAfter: true });
      } else {
        setListOpen(true);
      }
    });

    /* Only close when focus leaves the widget altogether (relatedTarget is null on blur/tab-away edge cases) */
    container.addEventListener('focusout', (event) => {
      if (event.relatedTarget && !container.contains(event.relatedTarget)) {
        window.clearTimeout(state.debounceTimer);
        setListOpen(false);
      }
    });

    input.addEventListener('input', () => {
      writeSavedFilter(input.value);
      scheduleLoad(input.value, { openAfter: true });
    });

    /* Explicit navigation keeps href handling consistent with keyboard Enter */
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
          const next = state.activeIndex < items.length - 1 ? state.activeIndex + 1 : 0;
          setActiveIndex(next, { scroll: true });
        }
      } else if (event.key === 'ArrowUp') {
        if (!listbox.hidden && items.length > 0) {
          event.preventDefault();
          const prev = state.activeIndex > 0 ? state.activeIndex - 1 : items.length - 1;
          setActiveIndex(prev, { scroll: true });
        }
      } else if (event.key === 'Enter' && !listbox.hidden && items.length > 0) {
        const targetItem = state.activeIndex >= 0 ? items[state.activeIndex] : items[0];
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

    document.addEventListener('click', (event) => {
      if (!container.contains(event.target)) {
        window.clearTimeout(state.debounceTimer);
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