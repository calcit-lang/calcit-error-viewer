import assert from 'node:assert/strict';
import test from 'node:test';
import * as clt from '../js-out/calcit.core.mjs';
import { decode_op, Op, parse_error_text as parseErrorResult, store } from '../js-out/app.schema.mjs';
import { updater } from '../js-out/app.updater.mjs';
import { comp_container, comp_header, comp_viewer, comp_entry, memof1_call_binary } from '../js-out/app.comp.container.mjs';
import { begin_memo_frame_$x_, finish_memo_frame_$x_, reset_component_caches_$x_ } from '../js-out/respo.memo.mjs';
import { new_reel } from '../js-out/reel.typed.mjs';
import { child_pair_value, component_$q_, component_tree } from '../js-out/respo.util.detect.mjs';
import { make_string } from '../js-out/respo.render.html.mjs';

const t = clt.init_tags(['states', 'cursor', 'data', 'viewer', 'pointer', 'event', 'click', 'children', 'some', 'toggle-core', 'toggle-cirru', 'show-core?', 'cirru?', 'set-error', 'set-repo', 'repo', 'message', 'stack', 'error-data', 'store']);
const map = clt._$n__$M_;
const list = clt._$L_;
const op = (...args) => clt._PCT__$o__$o_(Op, ...args);
const parse_error_text = (text) => {
  const result = parseErrorResult(text);
  assert.equal(clt._$n_enum_$o_nth(result, 0), clt.to_tag('ok'));
  return clt._$n_enum_$o_nth(result, 1);
};
const alertState = (...args) => clt.option_$o_unwrap(decode_op(clt._$o__$o_(t.states, ...args)));
const field = (v, k) => clt.option_$o_unwrap(clt.get(v, k));
const nth = (v, i) => clt.option_$o_unwrap(clt.get(v, i));

function coreClick(node) {
  if (node == null) return;
  if (component_$q_(node)) return coreClick(clt.option_$o_unwrap(component_tree(node)));
  const events = clt.get(node, t.event);
  if (clt._$n_enum_$o_nth(events, 0) === t.some && make_string(node).includes('calcit.core')) {
    const handler = clt.get(clt.option_$o_unwrap(events), t.click);
    if (clt._$n_enum_$o_nth(handler, 0) === t.some) return clt.option_$o_unwrap(handler);
  }
  const children = clt.get(node, t.children);
  if (clt._$n_enum_$o_nth(children, 0) === t.some) {
    const pairs = clt.option_$o_unwrap(children);
    for (let i = 0; i < clt.count(pairs); i++) {
      const result = coreClick(child_pair_value(nth(pairs, i)));
      if (result) return result;
    }
  }
}

test('nested and root state updates preserve the state tree, not a nested store', () => {
  const nested = updater(store, op(t.states, list(t.viewer), map(t.pointer, 2)), 'nested', 1);
  assert.equal(field(field(field(field(nested, t.states), t.viewer), t.data), t.pointer), 2);
  assert.equal((clt.get(field(nested, t.states), t.states).tag === 'some'), false);
  const root = updater(nested, alertState(list(), map(t.pointer, 1)), 'root', 2);
  assert.equal(field(field(field(root, t.states), t.data), t.pointer), 1);
  assert.equal((clt.get(field(root, t.states), t.viewer).tag === 'some'), true);
  const mixed = updater(root, op(t.states, list(t.viewer, 'item'), false), 'mixed', 3);
  assert.equal(field(field(field(field(mixed, t.states), t.viewer), 'item'), t.data), false);
  const mixedRoot = updater(mixed, op(t.states, list(2, 'item'), false), 'mixed-root', 4);
  assert.equal(field(field(field(field(mixedRoot, t.states), 2), 'item'), t.data), false);
  assert.throws(() => alertState(list(true), map()), /decode-map-as/);
  assert.throws(() => alertState('invalid-cursor', map()));
});

test('core visibility click dispatches one Enum accepted by the updater', () => {
  let next;
  const handler = coreClick(comp_header(map(t.cursor, list()), true));
  assert.equal(typeof handler, 'function');
  handler(null, (...args) => {
    assert.equal(args.length, 1);
    assert.equal(clt._$n_enum_$o_nth(args[0], 0), t['toggle-core']);
    next = updater(store, clt.option_$o_unwrap(decode_op(args[0])), 'click', 1);
  });
  assert.equal(field(next, t['show-core?']), false);
  next = updater(next, op(t['toggle-cirru']), 'cirru', 2);
  assert.equal(field(next, t['cirru?']), true);
});

test('loading error data preserves existing viewer state and visibility', () => {
  const invalid = parseErrorResult('{} (:message |missing-stack)');
  assert.equal(clt._$n_enum_$o_nth(invalid, 0), clt.to_tag('err'));
  assert.match(clt._$n_enum_$o_nth(invalid, 1), /Invalid error data/);
  const initial = updater(store, op(t.states, list(t.viewer), map(t.pointer, 0)), 'state', 1);
  const next = updater(initial, op(t['set-error'], parse_error_text('{} (:message |fixture) (:stack $ [])')), 'load', 2);
  assert.equal(field(clt.option_$o_unwrap(field(next, t['error-data'])), t.message), 'fixture');
  assert.equal(clt._$e_(field(initial, t.states), field(next, t.states)), true);
  assert.equal(field(next, t['show-core?']), true);
  assert.match(make_string(comp_container(new_reel(store), () => {})), /Error Viewer/);
  assert.match(make_string(comp_container(new_reel(next), () => {})), /Error Viewer/);
  const error = clt.option_$o_unwrap(field(next, t['error-data']));
  const emptyStack = make_string(comp_viewer(map(t.cursor, list()), error, true, false, ''));
  assert.match(emptyStack, /fixture/);
  assert.doesNotMatch(emptyStack, /No args|>Cirru</);
  const withFrame = updater(next, op(t['set-error'], parse_error_text('{} (:message |fixture)\n  :stack $ []\n    {} (:def |fixture/main!) (:kind :fn)\n      :args $ []\n      :code $ quote $ println |hello\n')), 'frame', 3);
  const framedError = clt.option_$o_unwrap(field(withFrame, t['error-data']));
  const selected = make_string(comp_viewer(map(t.cursor, list()), framedError, true, false, ''));
  assert.match(selected, /fixture/);
  assert.match(selected, /No args/);
  assert.match(selected, />Cirru</);
  assert.match(selected, /hello/);
  const missingFrame = make_string(comp_viewer(map(t.cursor, list(), t.data, map(t.pointer, 4)), framedError, true, false, ''));
  assert.match(missingFrame, /fixture/);
  assert.doesNotMatch(missingFrame, /No args|>Cirru</);
  // Error frames may name an unqualified or missing entry; keep the original dash fallback.
  const fnKind = clt.init_tags(['fn']).fn;
  for (const entry of ['fixture', '']) {
    const html = make_string(comp_entry(entry, fnKind, false, () => {}, 'calcit-lang/calcit-error-viewer'));
    assert.match(html, />-</);
    assert.doesNotMatch(html, /repo\.calcit-lang\.org\/calcit-viewer/);
    if (entry) assert.match(html, />fixture</);
  }
  // A leaf-root quote remains valid error source; use the public leaf/list API.
  const leaf = updater(next, op(t['set-error'], parse_error_text('{} (:message |leaf-fixture)\n  :stack $ []\n    {} (:def |fixture/leaf) (:kind :fn)\n      :args $ []\n      :code $ quote leaf-source\n')), 'leaf', 4);
  const leafError = clt.option_$o_unwrap(field(leaf, t['error-data']));
  const leafHtml = make_string(comp_viewer(map(t.cursor, list()), leafError, true, true, ''));
  assert.match(leafHtml, />leaf-source</);
  assert.match(leafHtml, /No args/);
});

test('viewer renders heterogeneous stack arguments', () => {
  const error = parse_error_text(`{} (:message |mixed-frame)
  :stack $ []
    {} (:def |fixture/mixed) (:kind :fn)
      :args $ [] |argument-text 17 false
        {} (:sample-key |sample-value)
      :code $ quote |argument-source
`);
  const html = make_string(comp_viewer(map(t.cursor, list()), error, true, false, ''));
  for (const value of ['argument-text', '17', 'false']) {
    assert.ok(html.includes(`>${value}<`), `expected rendered argument ${value}`);
  }
  assert.match(html, /sample-key.*sample-value/);
  assert.doesNotMatch(html, /No args/);
});

test('repo state and Calcit Viewer deep-link rendering for stack frames', () => {
  const withRepo = updater(store, op(t['set-repo'], 'https://github.com/calcit-lang/calcit-error-viewer/'), 'repo', 1);
  assert.equal(field(withRepo, t.repo), 'https://github.com/calcit-lang/calcit-error-viewer/');
  const fnKind = clt.init_tags(['fn']).fn;
  const linkedEntry = make_string(comp_entry('app.main/main!', fnKind, false, () => {}, 'https://github.com/calcit-lang/calcit-error-viewer/'));
  assert.match(linkedEntry, /href="https:\/\/repo\.calcit-lang\.org\/calcit-viewer\/\?repo=calcit-lang\/calcit-error-viewer&(?:amp;)?ns=app\.main&(?:amp;)?def=main%21"/);
  assert.match(linkedEntry, /target="_blank"/);
  assert.match(linkedEntry, /rel="noopener noreferrer"/);
  const unlinkedEntry = make_string(comp_entry('app.main/main!', fnKind, false, () => {}, ''));
  assert.doesNotMatch(unlinkedEntry, /repo\.calcit-lang\.org\/calcit-viewer/);
  const error = parse_error_text(`{} (:message |deeplink-fixture)
  :stack $ []
    {} (:def |app.util/empty?) (:kind :fn)
      :args $ []
      :code $ quote $ empty? x
`);
  const viewerHtml = make_string(comp_viewer(map(t.cursor, list()), error, true, false, 'calcit-lang/calcit-error-viewer'));
  assert.match(viewerHtml, /href="https:\/\/repo\.calcit-lang\.org\/calcit-viewer\/\?repo=calcit-lang\/calcit-error-viewer&(?:amp;)?ns=app\.util&(?:amp;)?def=empty%3F"/);
  assert.match(viewerHtml, /Open in Viewer/);
  assert.match(viewerHtml, /placeholder="owner\/repo \(Calcit Viewer\)"/);
});


test('header memo retains the Element on cache hits and recomputes for changed arguments', () => {
  let calls = 0;
  const build = (states, showCore) => { calls++; return comp_header(states, showCore); };
  const states = map(t.cursor, list());
  reset_component_caches_$x_();
  try {
    begin_memo_frame_$x_();
    const first = memof1_call_binary(build, states, false);
    const hit = memof1_call_binary(build, states, false);
    assert.equal(hit, first);
    assert.equal(calls, 1);
    const changed = memof1_call_binary(build, states, true);
    assert.notEqual(changed, first);
    assert.equal(calls, 2);
    finish_memo_frame_$x_();
  } finally { reset_component_caches_$x_(); }
});

test('header memo rejects invalid cached results on computation and cache hit', () => {
  for (const value of [null, store]) {
    let calls = 0;
    const build = () => { calls++; return value; };
    const states = map(t.cursor, list());
    reset_component_caches_$x_();
    try {
      begin_memo_frame_$x_();
      for (let i = 0; i < 2; i++) {
        assert.throws(() => memof1_call_binary(build, states, false), /Expected-memo-element/);
      }
      assert.equal(calls, 1);
      finish_memo_frame_$x_();
    } finally { reset_component_caches_$x_(); }
  }
});
