(() => {
  'use strict';
  const editor = $('#editor');
  const tags = new Set('p br div span b strong i em u s strike sup sub font h1 h2 h3 h4 h5 h6 pre code blockquote ul ol li table thead tbody tfoot tr td th a img figure figcaption video audio source hr'.split(' '));
  const allowedStyles = ['color', 'background-color', 'font-family', 'font-size', 'font-style',
    'font-weight', 'text-align', 'text-decoration', 'vertical-align', 'line-height', 'margin-left'];
  function httpUrl(value) {
    try { return ['https:', 'http:'].includes(new URL(value).protocol); }
    catch (_) { return false; }
  }
  function clean(input) {
    // Template contents are inert. Copy only document formatting and passive media references.
    const template = document.createElement('template');
    template.innerHTML = input;
    for (const node of Array.from(template.content.querySelectorAll('*'))) {
      const tag = node.localName;
      if (!tags.has(tag) || node.namespaceURI !== 'http://www.w3.org/1999/xhtml') {
        if (['script','style','iframe','object','embed','template','svg','math','form','input'].includes(tag)) node.remove();
        else node.replaceWith(...node.childNodes);
        continue;
      }
      const styles = allowedStyles.map(k => [k, node.style.getPropertyValue(k)])
          .filter(([,v]) => v && !/[()\\]/.test(v));
      for (const {name, value} of Array.from(node.attributes)) {
        const safe = (tag === 'a' && name === 'href' && httpUrl(value))
          || (['img','video','audio','source'].includes(tag) && name === 'src' &&
            (httpUrl(value) || (tag === 'img' && /^data:image\/(png|jpeg|gif|webp);base64,[a-z\d+/=\s]+$/i.test(value))))
          || (tag === 'img' && name === 'alt')
          || (['td','th'].includes(tag) && ['colspan','rowspan'].includes(name) && /^\d+$/.test(value))
          || (tag === 'font' && ['color','size','face'].includes(name))
          || (name === 'title') || (['video','audio'].includes(tag) && name === 'controls');
        if (!safe) node.removeAttribute(name);
      }
      for (const [k,v] of styles) node.style.setProperty(k,v);
    }
    return template.innerHTML;
  }
  editor.summernote({
    toolbar: [], disableDragAndDrop: true, height: 275, placeholder: 'Your text here...',
    callbacks: {
      summernoteAtMention: {getSuggestions: text => ['test1','test2','test3'].filter(name => name.includes(text))},
      onPaste(event) {
        event.preventDefault();
        const clipboard = (event.originalEvent || event).clipboardData;
        if (!clipboard) return;
        const html = clipboard.getData('text/html');
        if (html) editor.summernote('pasteHTML', clean(html));
        else editor.summernote('insertText', clipboard.getData('text/plain'));
      }
    }
  });
  const editable = document.querySelector('.note-editable');
  let selectedLink = null;
  let selectionText = '';
  const commands = new Set(['bold','italic','underline','strikethrough','superscript','subscript',
    'undo','redo','insertUnorderedList','insertOrderedList','justifyLeft','justifyCenter',
    'justifyRight','justifyFull','indent','outdent','formatBlock','fontName','fontSize','foreColor','backColor','insertTable']);
  function command(action, value) {
    if (!commands.has(action)) throw new Error('Unknown editor action');
    editor.summernote('restoreRange');
    editor.summernote(action, value);
    editor.summernote('saveRange');
  }
  function rememberSelection() {
    const selection = window.getSelection();
    selectionText = selection?.rangeCount && editable.contains(selection.anchorNode) ? selection.toString() : '';
    if (selectedLink && !selectedLink.contains(selection?.anchorNode || null)) selectedLink = null;
    editor.summernote('saveRange');
  }
  for (const event of ['keyup','mouseup','touchend']) editable.addEventListener(event, rememberSelection);
  editable.addEventListener('click', event => {
    const link = event.target.closest('a[href],img[src],video[src],video,audio[src],audio');
    selectedLink = link;
    if (link) {
      event.preventDefault();
      editor.summernote('saveRange');
    }
  });
  document.addEventListener('submit', event => event.preventDefault(), true);
  document.addEventListener('drop', event => event.preventDefault(), true);
  window.superoEditor = Object.freeze({
    command, restore: () => { editor.summernote('focus'); editor.summernote('restoreRange'); }, save: () => editor.summernote('saveRange'), focus: () => editor.summernote('focus'),
    lock: locked => editor.summernote(locked ? 'disable' : 'enable'),
    html: () => clean(editor.summernote('code')),
    setHtml: html => { selectedLink = null; selectionText = ''; editor.summernote('code', clean(html)); editor.summernote('saveRange'); },
    reset: () => { selectedLink = null; selectionText = ''; editor.summernote('reset'); },
    insert: html => {
      editor.summernote('restoreRange');
      editor.summernote('pasteHTML', clean(html));
      editor.summernote('saveRange');
    },
    link: () => selectedLink && editable.contains(selectedLink)
        ? selectedLink.getAttribute('href') || selectedLink.getAttribute('src') || selectedLink.querySelector('source')?.getAttribute('src') || ''
        : '', selection: () => selectionText,
    theme: dark => document.documentElement.classList.toggle('dark', dark)
  });
})();
