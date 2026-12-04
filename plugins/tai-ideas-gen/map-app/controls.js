// Embedded only in the MCP resource. The standalone project HTML stays offline.
window.sparkMapApp = (() => {
  const pending = new Map(), drafts = new Map();
  let nextId = 0, revision = '', render, busy = false, reading = false;
  const notice = message => { document.getElementById('error').textContent = message; };

  function send(method, params, id) {
    window.parent.postMessage({jsonrpc: '2.0', method, params, id}, '*');
  }
  function request(method, params) {
    return new Promise((resolve, reject) => {
      const id = ++nextId;
      const timer = setTimeout(() => {
        pending.delete(id);
        reject(Error('The conversation did not respond. Check the chat before retrying.'));
      }, 45000);
      pending.set(id, response => {
        clearTimeout(timer);
        if (response.error) reject(Error(response.error.message));
        else resolve(response.result);
      });
      send(method, params, id);
    });
  }
  window.addEventListener('message', event => {
    const msg = event.data;
    if (event.source !== window.parent || msg?.jsonrpc !== '2.0') return;
    if (msg.method === 'ping') {
      window.parent.postMessage({jsonrpc:'2.0', id:msg.id, result:{}}, '*');
    } else if (!msg.method && pending.has(msg.id)) {
      pending.get(msg.id)(msg);
      pending.delete(msg.id);
    }
  });
  async function tool(name, args) {
    const result = await request('tools/call', {name, arguments: args});
    if (result.isError) throw Error(result.content?.[0]?.text || 'Project update failed.');
    return result.structuredContent ?? JSON.parse(result.content[0].text);
  }
  function apply(result) {
    if (result.map && result.revision !== revision) {
      render(result.map);
      revision = result.revision;
    }
  }
  async function refresh() {
    if (reading || busy || document.hidden) return;
    reading = true;
    const before = revision;
    try {
      const result = await tool('read_map', {known_revision: before});
      if (!busy && before === revision) apply(result);
    } catch (error) { notice(error.message); }
    finally { reading = false; }
  }
  const token = crypto.randomUUID();
  const outgoing = new Map();
  let label = 'Conversation', ownAddress = '', destination = 'local', views = [];
  let updateAction, polling = false;
  function updatePicker() {
    const picker = document.getElementById('conversation');
    const local = views.find(view => view.id === ownAddress);
    const options = [['local', (local ? viewName(local) : label)+' (this chat)']];
    for (const view of views) if (view.id !== ownAddress) options.push([view.id,viewName(view)]);
    if (!options.some(([key]) => key === destination)) options.push([destination,'Selected conversation offline']);
    picker.replaceChildren(...options.map(([key,title]) => new Option(title,key)));
    picker.value = destination;
    updateAction?.();
  }
  function viewName(view) {
    return view.label + ' · ' + view.id.slice(0, 6);
  }
  async function messageHost(prompt) {
    const result = await request('ui/message',{role:'user', content:[{type:'text', text:prompt}]});
    if (result?.isError) throw Error('The host declined the message.');
  }
  async function pollConversations() {
    if (polling) return;
    polling = true;
    try {
      const result = await tool('poll_conversations', {token,label});
      if (ownAddress !== result.own || JSON.stringify(views) !== JSON.stringify(result.destinations)) {
        ownAddress = result.own;
        views = result.destinations;
        updatePicker();
      }
      for (const receipt of result.receipts) {
        const name = outgoing.get(receipt.id);
        if (!name) continue;
        const outcomes = {
          accepted:'Request accepted by '+name+'.',
          expired:'Request expired before '+name+' picked it up.',
          unconfirmed:'Delivery unconfirmed. Check '+name+' before resending.'
        };
        if (outcomes[receipt.state]) {
          outgoing.delete(receipt.id);
          notice(outcomes[receipt.state]);
        }
      }
      if (result.incoming) {
        let state = 'accepted';
        try { await messageHost(result.incoming.prompt); }
        catch (error) { state = 'unconfirmed'; notice(error.message); }
        await tool('report_delivery', {token, message_id:result.incoming.id, state});
      }
    } catch (error) { notice(error.message); }
    finally { polling = false; }
  }
  async function connect(load) {
    render = load;
    try {
      const host = await request('ui/initialize', {
        protocolVersion:'2026-01-26', appInfo:{name:'Spark map',version:'1.0.0'},
        appCapabilities:{availableDisplayModes:['inline','fullscreen']}
      });
      if (host.protocolVersion !== '2026-01-26') throw Error('Unsupported map host protocol.');
      send('ui/notifications/initialized', {});
      send('ui/notifications/size-changed', {height:600});
      label = host.hostInfo?.name || 'Conversation';
      updatePicker();
      const picker = document.getElementById('conversation');
      picker.onchange = () => { destination = picker.value; updateAction?.(); };
      document.getElementById('connection').hidden = false;
      await refresh();
      void pollConversations();
      setInterval(pollConversations, 5000);
      document.addEventListener('visibilitychange', pollConversations);
      setInterval(refresh, 6000);
      document.addEventListener('visibilitychange', refresh);
    } catch (error) { notice(error.message); }
  }
  function controls(spark, ideas, panel) {
    const draft = drafts.get(spark.id) || {action:'Feedback', text:'', other:''};
    drafts.set(spark.id, draft);
    const form = document.createElement('fieldset');
    form.style.cssText = 'border:0;padding:0;margin:18px 0';
    panel.append(form);
    function element(tag, label) {
      const el = document.createElement(tag);
      el.setAttribute('aria-label', label);
      form.append(el);
      return el;
    }
    function select(label, options, value) {
      const el = element('select', label);
      options.forEach(([key, title]) => el.add(new Option(title, key)));
      el.value = value;
      return el;
    }
    async function run(work) {
      if (busy) return;
      busy = true;
      form.disabled = true;
      notice('');
      try { await work(); }
      catch (error) { notice(error.message); }
      finally { busy = false; form.disabled = false; await refresh(); }
    }
    const status = select('Spark status', ['exploring','liked','parked','unliked'].map(s=>[s,s]), spark.status);
    status.onchange = () => run(async () => {
      try { apply(await tool('edit_spark', {spark_id:spark.id, revision, status:status.value})); }
      finally { status.value = spark.status; }
    });
    const actions = ['Feedback','Branch','Combine','Ask'];
    const action = select('Spark action', actions.map(s=>[s,s]), draft.action);
    const other = select('Second parent', [['','Choose a second spark'], ...ideas.filter(n=>n.id!==spark.id).map(n=>[n.id,n.id+' · '+n.title])], draft.other);
    const input = element('textarea', 'Your feedback or request');
    input.rows = 3;
    input.style.cssText = 'width:100%;margin:8px 0;padding:10px;font:inherit;border:1px solid #bccdbf;border-radius:9px';
    input.value = draft.text;
    const submit = element('button','Submit spark action');
    submit.className = 'parent-link';
    function update() {
      draft.action = action.value; draft.text = input.value; draft.other = other.value;
      other.hidden = action.value !== 'Combine';
      input.placeholder = {Feedback:'What works for you?',Branch:'Which direction should the branches explore?',Combine:'How should these sparks fit together?',Ask:'Ask about this spark…'}[action.value];
      submit.textContent = action.value === 'Feedback' ? 'Save feedback' : 'Send to conversation';
      submit.disabled = (action.value !== 'Feedback' && destination !== 'local' && !views.some(v=>v.id===destination)) ||
        (action.value === 'Combine' && !other.value) ||
        (['Feedback','Ask'].includes(action.value) && !input.value.trim());
    }
    action.onchange = other.onchange = input.oninput = update;
    updateAction = update;
    update();
    submit.onclick = () => run(async () => {
      const note = input.value.trim();
      if (action.value === 'Feedback') {
        const result = await tool('edit_spark', {spark_id:spark.id, revision, feedback:note});
        draft.text = '';
        apply(result);
      } else {
        const parents = [spark.id];
        if (action.value === 'Combine') parents.push(other.value);
        const prompt = action.value === 'Ask'
          ? 'Discuss spark '+spark.id+' using its current map record. '+note
          : 'Read the project map and feedback for '+parents.join(' and ')+'. Generate '+(parents.length>1?'combined':'branch')+' sparks and save them with add_sparks using '+parents.join(', ')+' as parent IDs. '+note;
        const target = views.find(view => view.id === destination);
        const name = target ? viewName(target) : label;
        try {
          if (destination === 'local') {
            await messageHost(prompt);
            notice('Sent to '+name+'.');
          } else {
            if (!target) throw Error('Selected conversation is offline.');
            const messageId = crypto.randomUUID();
            await tool('route_request', {token, destination:target.id, message_id:messageId, prompt});
            outgoing.set(messageId, name);
            notice('Queued for '+name+'.');
          }
        } catch (error) {
          const fallback = element('textarea', 'Request to paste into the conversation');
          fallback.readOnly = true;
          fallback.value = prompt;
          fallback.select();
          throw Error(error.message + ' Check '+name+' before pasting the prepared request there.');
        }
        draft.text = input.value = '';
        update();
      }
    });
  }
  return {connect, controls};
})();
