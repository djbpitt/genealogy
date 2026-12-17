(() => {
  const DEBOUNCE_MS = 150;
  
  function start() {
    const container = document.querySelector('#splash [data-lookup-kind="person"]');
    if (! container) {
      return;
    }
    
    const input = container.querySelector('input');
    const toggleButton = container.querySelector('button[type="button"]');
    const listbox = container.querySelector('ul');
    
    if (! input || ! toggleButton || ! listbox) {
      return;
    }
    
    let activeIndex = -1;
    let debounceTimer = null;
    let abortController = null;
    let hasLoadedUnfiltered = false;
    
    const setListOpen = (open) => {
      listbox.hidden = ! open;
      if (! open) {
        setActiveIndex(-1);
      }
    };
    
    const getItems = () => Array. from (listbox.querySelectorAll(':scope > li'));
    
    const setActiveIndex = (index) => {
      const items = getItems();
      items.forEach((li) => li.classList.remove('is-active'));
      
      if (index < 0 || index >= items.length) {
        activeIndex = -1;
        return;
      }
      
      activeIndex = index;
      const current = items[activeIndex];
      current.classList.add('is-active');
      current.scrollIntoView({
        block: 'nearest'
      });
    };
    
    const buildFragmentUrl = (query) => {
      const base = 'fragment-populate-persons';
      const trimmed = query.trim();
      if (! trimmed) {
        return base;
      }
      const params = new URLSearchParams({
        q: trimmed
      });
      return `${base}?${params.toString()}`;
    };
    
    /* Use HTML parser because mimetype is XML and would require root element */
    const renderFragmentHtml = (html) => {
      const parser = new DOMParser();
      const parsedDoc = parser.parseFromString(html.trim(), 'text/html');
      
      const returnedList = parsedDoc.body.querySelector('ul');
      const rawItems = returnedList ? Array. from (returnedList.querySelectorAll(':scope > li')): Array. from (parsedDoc.body.querySelectorAll('li'));
      
      const items = rawItems.map((li) => document.importNode(li, true));
      listbox.replaceChildren(...items);
      setActiveIndex(-1);
    };
    
    const loadPersons = async (query, {
      openAfter = true
    } = {
    }) => {
      const trimmed = query.trim();
      
      if (! trimmed && hasLoadedUnfiltered && listbox.children.length > 0) {
        if (openAfter) {
          setListOpen(true);
        }
        return;
      }
      
      if (abortController) {
        abortController.abort();
      }
      abortController = new AbortController();
      
      try {
        const response = await fetch(buildFragmentUrl(trimmed), {
          signal: abortController.signal,
          headers: {
            Accept: 'text/html'
          }
        });
        
        if (! response.ok) {
          throw new Error(`Request failed with status ${response.status}`);
        }
        
        const html = await response.text();
        renderFragmentHtml(html);
        
        if (! trimmed) {
          hasLoadedUnfiltered = true;
        }
        
        if (openAfter) {
          setListOpen(true);
        }
      }
      catch (err) {
        if (err.name === 'AbortError') {
          return;
        }
        console.error('Person lookup fetch failed:', err);
      }
    };
    
    toggleButton.addEventListener('click', () => {
      const willOpen = listbox.hidden;
      if (! willOpen) {
        setListOpen(false);
        return;
      }
      loadPersons(input.value, {
        openAfter: true
      });
    });
    
    input.addEventListener('input', () => {
      window.clearTimeout(debounceTimer);
      const trimmed = input.value.trim();
      
      if (! trimmed) {
        setListOpen(false);
        return;
      }
      
      debounceTimer = window.setTimeout(() => {
        loadPersons(input.value, {
          openAfter: true
        });
      },
      DEBOUNCE_MS);
    });
    
    input.addEventListener('keydown', (event) => {
      const items = getItems();
      
      if (event.key === 'ArrowDown') {
        if (listbox.hidden && input.value.trim()) {
          event.preventDefault();
          loadPersons(input.value, {
            openAfter: true
          });
          return;
        }
        if (! listbox.hidden && items.length > 0) {
          event.preventDefault();
          const next = activeIndex < items.length - 1 ? activeIndex + 1: 0;
          setActiveIndex(next);
        }
      } else if (event.key === 'ArrowUp') {
        if (! listbox.hidden && items.length > 0) {
          event.preventDefault();
          const prev = activeIndex > 0 ? activeIndex - 1: items.length - 1;
          setActiveIndex(prev);
        }
      } else if (event.key === 'Enter' && ! listbox.hidden && items.length > 0) {
        const targetItem = activeIndex >= 0 ? items[activeIndex]: items[0];
        const link = targetItem ?.querySelector('a[href]');
        if (link) {
          event.preventDefault();
          window.location.assign(link.getAttribute('href'));
        }
      } else if (event.key === 'Escape') {
        if (! listbox.hidden) {
          event.preventDefault();
          setListOpen(false);
        }
      }
    });
    
    document.addEventListener('click', (event) => {
      if (! container.contains(event.target)) {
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