
{}
  :about "|Machine-generated snapshot. Do not edit directly — changes will be overwritten. Use `calcit query` to inspect and `calcit edit`/`calcit tree` to modify. Run `calcit docs agents --contract` before mutations; use `--full` for first orientation or changed contract digest. Manual edits must follow format and schema conventions, then run `calcit edit format`."
  :package |app
  :entries $ {} $ :default
    {} (:init-fn 'app.main/main!) (:reload-fn 'app.main/reload!) (:target :browser)
      :modules $ []
      :type-slots $ {} $ :dispatch-op 'app.schema/Op
  :files $ {}
    'app.comp.container $ %{} 'FileEntry
      :defs $ {}
        'ClickTarget $ %{} 'CodeEntry
          :code $ quote $ deftrait ClickTarget
            .click! $ Fn app.comp.container/ClickTarget $ -> Unit
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :browser)
            :names $ {} $ :click! |click
          :schema $ quote Trait
        'click-load! $ %{} 'CodeEntry
          :code $ quote $ defn click-load! ()
            if-let
              target $ browser/query-selector |#load
              .click! $ js-cast target 'app.comp.container/ClickTarget
              , &unit
          :schema $ quote $ Fn (-> Unit) (:features :js-ffi)
        'comp-container $ %{} 'CodeEntry
          :code $ quote $ defcomp comp-container (reel on-control)
            let
                store $ :store reel
                states $ :states store
              div
                {}
                  :class-name $ str-spaced css/global css/fullscreen css/column
                  :style $ {} $ :color (hsl 0 0 80)
                match (:error-data store)
                  (:some error-data)
                    div
                      {} $ :class-name css/expand
                      comp-viewer (>> states :viewer) error-data (:show-core? store) (:cirru? store) (:repo store)
                  (:none)
                    div
                      {} $ :class-name $ str-spaced css/expand css/column
                      div
                        {} $ :style $ {} (:max-width 420) (:width |100%) (:margin "|0 auto")
                        comp-repo-bar $ :repo store
                      div
                        {}
                          :class-name $ str-spaced css/expand css/center css-main
                          :on-click $ fn (e d!)
                            fn-type $ Fn respo.schema/RespoEvent
                              Fn schema/Op (-> Unit) (:features :io :state)
                              -> Unit
                              :features :io :state
                            click-load!
                        memof1-call-binary comp-header (>> states :header) (:show-core? store)
                        <> "|Click to load error info in Cirru Edn"
                if dev?
                  div ({})
                    comp-typed-reel (>> states :reel) reel ({}) on-control
                  span $ {}
                if dev?
                  div ({})
                    comp-inspect |Store store $ {} $ :bottom 4
                  span $ {}
          :schema $ quote $ Fn (reel.typed/State schema/Op schema/Store)
            Fn reel.typed/Control (-> Unit) (:features :io :state)
            -> respo.schema/Component
            :features :io :js-ffi :state
        'comp-entry $ %{} 'CodeEntry
          :code $ quote $ defcomp comp-entry (entry kind selected? on-select repo)
            let
                parts $ split-once entry |/
                ns $ match parts
                  (:some pair)
                    let
                        s $ .unwrap-or (first pair) |
                      if (empty? s) |- s
                  (:none)
                    if (empty? entry) |- entry
                def-name $ match parts
                  (:some pair)
                    let
                        s $ .unwrap-or (last pair) |
                      if (empty? s) |- s
                  (:none) |-
                viewer-url $ schema/build-viewer-entry-url repo entry
              div
                {}
                  :class-name $ str-spaced css/row-parted style-entry
                  :style $ if selected?
                    {} $ :background-color $ hsl 0 0 22
                    {}
                  :on-click $ fn (e d!)
                    fn-type $ Fn respo.schema/RespoEvent
                      Fn schema/Op $ -> Unit
                      -> Unit
                    on-select d!
                div
                  {} $ :style $ merge
                    {} (:display :inline-block) (:vertical-align :top)
                  div
                    {} (:class-name css/font-code)
                      :style $ {} $ :line-height |22px
                    <> def-name
                  div
                    {} $ :style $ {} (:font-size 10) (:line-height |14px)
                    <> ns
                div
                  {} $ :class-name css/row-middle
                  match viewer-url
                    (:some url)
                      a $ {} (:href url) (:target |_blank) (:rel "|noopener noreferrer") (:class-name style-viewer-link) (:inner-text "|Viewer ↗") (:title "|Open definition in Calcit Viewer")
                    (:none)
                      span $ {}
                  match kind
                    :syntax $ <> |syntax $ str-spaced style-tag style-color-syntax
                    :macro $ <> |macro $ str-spaced style-tag style-color-macro
                    :fn $ <> |fn $ str-spaced style-tag style-color-fn
                    _ $ <> $ str kind
          :schema $ quote $ Fn String Tag Bool
            Fn
              Fn schema/Op $ -> Unit
              -> Unit
            , String (-> respo.schema/Component)
        'comp-header $ %{} 'CodeEntry
          :code $ quote $ defn comp-header (states show-core?)
            let
                error-plugin $ use-prompt (>> states :error)
                  {} (:title "|Error text") (:multiline? true) (:placeholder "|content from .calcit-error.cirru")
                    :input-style $ {} (:font-family ui/font-code) (:white-space :nowrap) (:min-height 320)
                    :card-style $ {} $ :max-width |1000px
                    :validator $ fn (text)
                      fn-type $ Fn String $ -> String
                      match (app.schema/parse-error-text text)
                        (:ok _) |
                        (:err message) message
              div
                {} (:class-name css/row-middle)
                  :style $ {} (:height 40) (:padding "|0 8px") (:width "|calc(20% - 16px)")
                <> "|Error Viewer" $ {} (:font-family ui/font-fancy) (:font-size 20) (:font-weight 300)
                space-x 8
                a $ {} (:inner-text "|Load Text") (:class-name css/link) (:id |load)
                  :on-click $ fn (e d!)
                    fn-type $ Fn respo.schema/RespoEvent
                      Fn schema/Op $ -> Unit
                      -> Unit
                    .show error-plugin d! $ fn (text)
                      fn-type $ Fn String $ -> Unit
                      match (app.schema/parse-error-text text)
                        (:ok data)
                          d! $ app.schema/Op :set-error data
                        (:err _) &unit
                    , &unit
                space-x 8
                span $ {} (:inner-text |calcit.core)
                  :style $ if show-core?
                    {} (:font-size 12) (:cursor :pointer) (:user-select :none)
                      :color $ hsl 200 90 80
                    {} (:font-size 12) (:cursor :pointer) (:user-select :none)
                      :color $ hsl 0 0 40
                  :on-click $ fn (e d!)
                    fn-type $ Fn respo.schema/RespoEvent
                      Fn schema/Op $ -> Unit
                      -> Unit
                    d! $ app.schema/Op :toggle-core
                .render error-plugin
          :schema $ quote $ Fn respo.schema/States Bool (-> respo.schema/Element) (:features :io :state)
        'comp-repo-bar $ %{} 'CodeEntry
          :code $ quote $ defn comp-repo-bar (repo)
            div
              {} (:class-name css/row-middle)
                :style $ {} (:padding "|4px 8px")
                  :border-bottom $ str "|1px solid " $ hsl 0 0 70 0.15
                  :gap 6
              span $ {} (:inner-text |Repo)
                :style $ {} (:font-size 11)
                  :color $ hsl 0 0 60
                  :white-space :nowrap
              input $ {} (:value repo) (:placeholder "|owner/repo (Calcit Viewer)")
                :title "|GitHub owner/repo or URL for Calcit Viewer deep links"
                :style $ {} (:flex 1) (:min-width 0)
                  :background-color $ hsl 0 0 12
                  :color $ hsl 0 0 85
                  :border $ str "|1px solid " $ hsl 0 0 35
                  :border-radius |3px
                  :padding "|2px 6px"
                  :font-size 12
                  :font-family ui/font-code
                  :outline :none
                :on-input $ fn (e d!)
                  fn-type $ Fn respo.schema/RespoEvent
                    Fn schema/Op $ -> Unit
                    -> Unit
                  let
                      next-repo $ match
                        js-nullish->option $ :value e
                        (:some event-value)
                          match event-value
                            (String s) s
                            (Number n) (to-string n)
                            (Bool b) (to-string b)
                            (Tag t) (to-string t)
                            _ |
                        (:none) |
                    d! $ app.schema/Op :set-repo next-repo
          :schema $ quote $ Fn String (-> respo.schema/Element) (:features :js-ffi)
        'comp-tiny-entry $ %{} 'CodeEntry
          :code $ quote $ defn comp-tiny-entry (path selected?)
            div
              {} (:class-name style-tiny-entry)
                :style $ if selected?
                  {} $ :background-color $ hsl 0 0 22
                  {}
              <> path
          :schema $ quote $ Fn String Bool (-> respo.schema/Element)
        'comp-viewer $ %{} 'CodeEntry
          :code $ quote $ defcomp comp-viewer (states error-data show-core? cirru? repo)
            let
                cursor $ match (get states :cursor)
                  (:some v)
                    decode-map-as v $ List respo.schema/CoordKey
                  (:none)
                    assert-type ([]) (List respo.schema/CoordKey)
                state $ match (get states :data)
                  (:none) (app.schema/ViewerState :pointer 0)
                  (:some raw-state)
                    match (try-struct->map raw-state)
                      (:some m) (decode-map-as m app.schema/ViewerState)
                      (:none) (decode-map-as raw-state app.schema/ViewerState)
                stack $ :stack error-data
                target-option $ get stack $ :pointer state
              div
                {} $ :class-name $ str-spaced css/expand css/row
                div
                  {} (:class-name css/column)
                    :style $ {} (:width |20%)
                      :border-right $ str "|1px solid " $ hsl 0 0 70 0.2
                      :overflow :auto
                  memof1-call-binary comp-header (>> states :header) show-core?
                  comp-repo-bar repo
                  keyed->
                    {}
                      :class-name $ str-spaced css/expand css/column
                      :style $ {} $ :padding "|20px 0 120px 0"
                    -> stack $ map-indexed $ fn (idx info)
                      let
                          selected? $ = idx $ :pointer state
                        if
                          and (not show-core?)
                            starts-with? (:def info) |calcit.core/
                          keyed-element idx $ comp-tiny-entry (:def info) selected?
                          keyed-component idx $ comp-entry (:def info) (:kind info) selected?
                            fn (d!)
                              d! $ app.schema/Op :states cursor $ respo.schema/state-value (assoc state :pointer idx)
                            , repo
                div
                  {}
                    :class-name $ str-spaced css/expand css/column
                    :style $ {} $ :padding "|0 8px"
                  div
                    {} (:class-name css/row-parted)
                      :style $ {} (:color :red) (:font-size 16)
                    <> $ :message error-data
                    if-let (target target-option)
                      div
                        {} $ :class-name css/row-middle
                        match
                          schema/build-viewer-entry-url repo $ :def target
                          (:some url)
                            a $ {} (:href url) (:target |_blank) (:rel "|noopener noreferrer") (:class-name style-viewer-link) (:inner-text "|Open in Viewer ↗") (:title "|Open selected definition in Calcit Viewer")
                          (:none)
                            span $ {}
                        span $ {} (:inner-text |Cirru)
                          :style $ if cirru?
                            {} (:cursor :pointer) (:user-select :none)
                              :color $ hsl 200 90 80
                            {} (:cursor :pointer) (:user-select :none)
                              :color $ hsl 0 0 40
                          :on-click $ fn (e d!)
                            d! $ app.schema/Op :toggle-cirru
                      div $ {}
                  if-let (target target-option)
                    let
                        code-list-option $ .to-list $ :code target
                      div
                        {} $ :class-name $ str-spaced css/expand css/column
                        div
                          {} $ :class-name css-args-area
                          if
                            empty? $ :args target
                            div ({})
                              <> "|No args" $ {} (:font-family ui/font-fancy) (:padding "|0 9px")
                            keyed-> ({})
                              -> (:args target)
                                map-indexed $ fn (idx arg)
                                  keyed-element idx $ div
                                    {} $ :class-name css/row-middle
                                    <> (str idx)
                                      {} (:margin "|0 6px") (:font-size 12)
                                        :color $ hsl 0 0 80 0.5
                                        :font-family ui/font-code
                                    space-x 4
                                    if
                                      or
                                        &= :syntax $ :kind target
                                        &= :macro $ :kind target
                                      <> $ format-to-lisp arg
                                      <> $ format-arg-value arg
                        space-y 8
                        div
                          {}
                            :class-name $ str-spaced css/expand css/column css/font-code
                            :style $ {} (:white-space :pre) (:line-height |21px)
                              :border $ str "|1px solid " $ hsl 0 0 60 0.2
                              :padding "|8px 8px"
                          match code-list-option
                            (:some code-list)
                              if cirru?
                                div
                                  {} (:class-name css/expand)
                                    :style $ {} (:background-color :black) (:padding "|40px 8px 80px 8px")
                                  render-expr $ decode-map-as code-list $ List calcit-theme.schema/CirruNode
                                pre $ {}
                                  :style $ {} (:font-family ui/font-code) (:padding-bottom 120)
                                  :innerHTML $
                                    js-cast generateHtml $ Fn String $ -> String
                                    trim $ format-cirru $ [] code-list
                            (:none)
                              <> $ .unwrap $ .leaf-text (:code target)
                    div ({}) (<> |nothing)
          :schema $ quote $ Fn respo.schema/States schema/ErrorData Bool Bool String (-> respo.schema/Component) (:features :io :js-ffi :state) (:open :decode)
        'css-args-area $ %{} 'CodeEntry
          :code $ quote $ defstyle css-args-area
            {} $ |& $ {} (:white-space :pre) (:font-family ui/font-code) (:line-height |21px) (:max-height |40vh) (:overflow :auto)
              :border $ str "|1px solid " $ hsl 0 0 60 0.3
          :schema $ quote String
        'css-main $ %{} 'CodeEntry
          :code $ quote $ defstyle css-main
            {} $ |& $ {} (:font-family ui/font-fancy) (:font-size 24) (:font-weight 300)
              :color $ hsl 0 0 70
              :cursor :pointer
          :schema $ quote String
        'format-arg-value $ %{} 'CodeEntry
          :code $ quote $ defn format-arg-value (v)
            match v
              (String s) s
              (Number n) (str n)
              (Bool b) (str b)
              (Tag t) (str t)
              (CirruQuote q) (format-cirru-edn q)
              (List xs) (format-cirru-edn xs)
              (Map m) (format-cirru-edn m)
          :schema $ quote $ Fn schema/ArgValue (-> String)
        'memof1-call-binary $ %{} 'CodeEntry
          :code $ quote $ defn memof1-call-binary (f first-arg second-arg)
            let
                value $ respo.memo/memo-value-by :header f first-arg second-arg
              if (respo.util.detect/element? value) value $ raise |Expected-memo-element
          :schema $ quote $ Fn
            Fn respo.schema/States Bool (-> respo.schema/Element) (:features :io :state)
            , respo.schema/States Bool (-> respo.schema/Element) (:features :erased-cache :io :state) (:open :decode)
        'style-color-fn $ %{} 'CodeEntry
          :code $ quote $ defstyle style-color-fn
            {} $ |& $ {}
              :background-color $ hsl 20 90 30
          :schema $ quote String
        'style-color-macro $ %{} 'CodeEntry
          :code $ quote $ defstyle style-color-macro
            {} $ |& $ {}
              :background-color $ hsl 20 80 38
          :schema $ quote String
        'style-color-syntax $ %{} 'CodeEntry
          :code $ quote $ defstyle style-color-syntax
            {} $ |& $ {}
              :background-color $ hsl 200 80 30
          :schema $ quote String
        'style-entry $ %{} 'CodeEntry
          :code $ quote $ defstyle style-entry
            {} $ |& $ {} (:padding "|0 8px")
              :border-bottom $ str "|1px solid " $ hsl 0 0 50 0.3
              :cursor :pointer
              :min-height |48px
          :schema $ quote String
        'style-tag $ %{} 'CodeEntry
          :code $ quote $ defstyle style-tag
            {} $ |& $ {} (:color :white) (:margin-left 8) (:padding "|0 4px") (:font-size 12) (:line-height |18px) (:display :inline-block) (:border-radius |4px)
          :schema $ quote String
        'style-tiny-entry $ %{} 'CodeEntry
          :code $ quote $ defstyle style-tiny-entry
            {} $ |& $ {} (:padding "|0 8px")
              :border-bottom $ str "|1px solid " $ hsl 0 0 50 0.3
              :opacity 0.5
          :schema $ quote String
        'style-viewer-link $ %{} 'CodeEntry
          :code $ quote $ defstyle style-viewer-link
            {}
              |& $ {}
                :color $ hsl 200 80 72
                :font-size 11
                :text-decoration :none
                :margin-right 6
                :white-space :nowrap
              |&:hover $ {} $ :text-decoration :underline
          :schema $ quote String
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.comp.container $ :require (respo-ui.core :as ui)
          respo.core :refer $ defcomp defeffect <> >> div button textarea span input keyed-> keyed-component keyed-element pre a
          respo.comp.space :refer $ space-x space-y
          reel.comp.reel :refer $ comp-typed-reel
          respo.comp.inspect :refer $ comp-inspect
          app.config :refer $ dev?
          respo.util.format :refer $ hsl
          respo-alerts.core :refer $ use-prompt
          calcit-theme.comp.expr :refer $ render-expr
          |cirru-color :refer $ generateHtml
          respo.css :refer $ defstyle
          respo-ui.css :as css
          app.schema :as schema
          js-ffi.browser :as browser
    'app.config $ %{} 'FileEntry
      :defs $ {}
        'dev? $ %{} 'CodeEntry
          :code $ quote $ def dev?
            = |dev $ .unwrap-or (get-env |mode) |release
          :schema $ quote Bool
        'exposed-port $ %{} 'CodeEntry
          :code $ quote $ def exposed-port
            let
                raw $ .unwrap-or (get-env |exposed-port) |6011
                parsed $ result:unwrap-or (parse-float raw) 6011
              if
                and (integer? parsed) (>= parsed 1) (<= parsed 65535)
                , parsed 6011
          :schema $ quote Number
        'initial-repo $ %{} 'CodeEntry
          :code $ quote $ def initial-repo
            trim $ .unwrap-or (get-env |repo) |
          :schema $ quote String
        'site $ %{} 'CodeEntry
          :code $ quote $ def site
            {} (:dev-ui |http://localhost:8100/main-fonts.css) (:release-ui |http://cdn.tiye.me/favored-fonts/main-fonts.css) (:cdn-url |http://cdn.tiye.me/calcit-workflow/) (:title |Calcit) (:icon |http://cdn.tiye.me/logo/mvc-works.png) (:storage-key |workflow)
          :schema $ quote $ Map Tag String
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.config
    'app.main $ %{} 'FileEntry
      :defs $ {}
        '*reel $ %{} 'CodeEntry
          :code $ quote $ defref *reel
            typed/new-reel $ assoc schema/store :repo config/initial-repo
          :schema $ quote $ Ref (typed/State schema/Op schema/Store)
        'dispatch! $ %{} 'CodeEntry
          :code $ quote $ defn dispatch! (action)
            when config/dev? $ match action
              (:states _ _) &unit
              _ $ js/console.log |Dispatch: action
            reset! *reel $ typed/record-op updater @*reel action (generate-id!) (js-ffi.shared/now-ms)
            render-app!
            , &unit
          :schema $ quote $ Fn schema/Op (-> Unit) (:features :io :js-ffi :state)
        'fetch-error-file! $ %{} 'CodeEntry
          :code $ quote $ defn fetch-error-file! () (fn-type Async)
            match
              calcit.js/js-await $ js-ffi.shared/fetch-response $ str |http://localhost: config/exposed-port |/load-error
              (:ok response)
                if (response :ok?)
                  match
                    calcit.js/js-await $ js-ffi.shared/response-text response
                    (:ok text)
                      match (app.schema/parse-error-text text)
                        (:ok data)
                          dispatch! $ app.schema/Op :set-error data
                        (:err message)
                          do
                              js-cast hud! $ Fn String String $ -> Unit
                              , |error message
                            , &unit
                    (:err error) (js/console.error "|Failed to load" error)
                  js/console.error "|Failed to load" response
              (:err error) (js/console.error "|Failed to load" error)
            , &unit
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'main! $ %{} 'CodeEntry
          :code $ quote $ defn main! ()
            println "|Running mode:" $ if config/dev? |dev |release
            if config/dev? $ calcit.js/load-console-formatter!
            render-app!
            listen-devtools! |a on-control!
            browser/add-event-listener! |beforeunload $ fn (event) (persist-storage!)
            browser/add-event-listener! |keydown $ fn (event)
              let
                  keyboard $ browser/keyboard-event-host event
                if
                  and (keyboard :meta-key?)
                    = |e $ browser/keyboard-event-key keyboard
                  app.comp.container/click-load!
                  , &unit
            fetch-error-file!
            repeat! 60 persist-storage!
            browser/add-event-listener! |visibilitychange $ fn (event)
              match (browser/visibility-state)
                (:visible) (fetch-error-file!)
                _ &unit
              , &unit
            println "|App started."
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'mount-target $ %{} 'CodeEntry
          :code $ quote $ def mount-target
            .unwrap $ respo.ffi.browser/query-selector |.app
          :schema $ quote respo.dom/DomElement
        'on-control! $ %{} 'CodeEntry
          :code $ quote $ defn on-control! (control)
            reset! *reel $ typed/apply-control updater @*reel control
            render-app!
            , &unit
          :schema $ quote $ Fn typed/Control (-> Unit) (:features :io :js-ffi :state)
        'persist-storage! $ %{} 'CodeEntry
          :code $ quote $ defn persist-storage! ()
            browser/storage-set!
              .unwrap $ get config/site :storage-key
              format-cirru-edn $ :store @*reel
            , &unit
          :schema $ quote $ Fn (-> Unit) (:features :js-ffi :state)
        'reload! $ %{} 'CodeEntry
          :code $ quote $ defn reload! ()
            if (js-nullish? build-errors)
              do (clear-cache!)
                reset! *reel $ typed/refresh updater @*reel schema/store
                render-app!
                (js-cast hud! (Fn String String (-> Unit)))
                  , |ok~ |Ok
              (js-cast hud! (Fn String (JsNullish JsObject) (-> Unit)))
                , |error build-errors
            , &unit
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'render-app! $ %{} 'CodeEntry
          :code $ quote $ defn render-app! ()
            render-with! mount-target
              fn () $ comp-container @*reel on-control!
              fn (raw-op)
                match (schema/decode-op raw-op)
                  (:some action) (dispatch! action)
                  (:none) (eprintln "|Unknown op:" raw-op)
                , &unit
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'repeat! $ %{} 'CodeEntry
          :code $ quote $ defn repeat! (duration cb)
            browser/set-timeout!
              fn () (cb) (repeat! duration cb)
              * 1000 duration
            , &unit
          :schema $ quote $ Fn Number
            Fn (-> Unit) (:features :js-ffi :state)
            -> Unit
            :features :js-ffi :state
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.main $ :require
          respo.core :refer $ render-with! clear-cache!
          app.comp.container :refer $ comp-container
          app.updater :refer $ updater
          app.schema :as schema
          reel.util :refer $ listen-devtools!
          reel.typed :as typed
          app.config :as config
          |./calcit.build-errors :default build-errors
          |bottom-tip :default hud!
          js-ffi.browser :as browser
    'app.schema $ %{} 'FileEntry
      :defs $ {}
        'ArgAtom $ %{} 'CodeEntry
          :code $ quote $ defunion ArgAtom String Number Bool Tag CirruQuote
          :schema $ quote UnionDef
        'ArgValue $ %{} 'CodeEntry
          :code $ quote $ defunion ArgValue ArgAtom (List ArgAtom) (Map Tag ArgAtom)
          :schema $ quote UnionDef
        'ErrorData $ %{} 'CodeEntry
          :code $ quote $ defstruct ErrorData (:message String)
            :stack $ List app.schema/ErrorFrame
          :schema $ quote StructDef
        'ErrorFrame $ %{} 'CodeEntry
          :code $ quote $ defstruct ErrorFrame (:def String) (:kind Tag)
            :args $ List ArgValue
            :code CirruQuote
          :schema $ quote StructDef
        'Op $ %{} 'CodeEntry
          :code $ quote $ defenum Op
            :states (List respo.schema/CoordKey) respo.schema/StateValue
            :set-error app.schema/ErrorData
            :set-repo String
            :toggle-core
            :toggle-cirru
          :schema $ quote EnumDef
        'RawErrorField $ %{} 'CodeEntry
          :code $ quote $ defunion RawErrorField String
            List $ Map Tag RawFrameField
          :schema $ quote UnionDef
        'RawFrameField $ %{} 'CodeEntry
          :code $ quote $ defunion RawFrameField String Tag CirruQuote (List ArgValue)
          :schema $ quote UnionDef
        'Store $ %{} 'CodeEntry
          :code $ quote $ defstruct Store
            :error-data $ Option app.schema/ErrorData
            :show-core? Bool
            :cirru? Bool
            :repo String
            :states $ Map respo.schema/CoordKey respo.schema/StateValue
          :schema $ quote StructDef
        'ViewerState $ %{} 'CodeEntry
          :code $ quote $ defstruct ViewerState (:pointer Number)
          :schema $ quote StructDef
        'build-viewer-def-url $ %{} 'CodeEntry
          :code $ quote $ defn build-viewer-def-url (repo ns def-name)
            let
                ns-trimmed $ trim ns
                def-trimmed $ trim def-name
              if
                or (empty? ns-trimmed) (empty? def-trimmed)
                , None $ match (normalize-viewer-repo repo)
                  (:some normalized-repo)
                    match (split-once normalized-repo |/)
                      (:some repo-pair)
                        Some $ str |https://repo.calcit-lang.org/calcit-viewer/?repo=
                          encode-uri-component $ .unwrap-or (first repo-pair) |
                          , |/
                            encode-uri-component $ .unwrap-or (last repo-pair) |
                            , |&ns= (encode-uri-component ns-trimmed) |&def= $ encode-uri-component def-trimmed
                      (:none) None
                  (:none) None
          :schema $ quote $ Fn String String String
            -> $ Option String
          :tests $ []
            %{} 'TestEntry (:name |valid-owner-repo)
              :code $ quote $ assert= (app.schema/build-viewer-def-url |calcit-lang/calcit-error-viewer |app.main |render-app)
                Some |https://repo.calcit-lang.org/calcit-viewer/?repo=calcit-lang/calcit-error-viewer&ns=app.main&def=render-app
            %{} 'TestEntry (:name |github-url-normalization)
              :code $ quote $ do
                assert=
                  app.schema/build-viewer-def-url "|  https://github.com/calcit-lang/calcit-error-viewer/  " |app.schema |Store
                  Some |https://repo.calcit-lang.org/calcit-viewer/?repo=calcit-lang/calcit-error-viewer&ns=app.schema&def=Store
                assert=
                  app.schema/build-viewer-def-url |https://github.com/calcit-lang/calcit-error-viewer.git |app.schema |Op
                  Some |https://repo.calcit-lang.org/calcit-viewer/?repo=calcit-lang/calcit-error-viewer&ns=app.schema&def=Op
                assert=
                  app.schema/build-viewer-def-url |github.com/calcit-lang/calcit-error-viewer/tree/main |app.config |dev?
                  Some |https://repo.calcit-lang.org/calcit-viewer/?repo=calcit-lang/calcit-error-viewer&ns=app.config&def=dev%3F
            %{} 'TestEntry (:name |empty-or-invalid-returns-none)
              :code $ quote $ do
                assert= (app.schema/build-viewer-def-url | |app.main |main!) None
                assert= (app.schema/build-viewer-def-url "|   " |app.main |main!) None
                assert= (app.schema/build-viewer-def-url |calcit-lang |app.main |main!) None
                assert= (app.schema/build-viewer-def-url |calcit-lang/ |app.main |main!) None
                assert= (app.schema/build-viewer-def-url |/calcit-error-viewer |app.main |main!) None
                assert= (app.schema/build-viewer-def-url |calcit-lang/calcit-error-viewer | |main!) None
                assert= (app.schema/build-viewer-def-url |calcit-lang/calcit-error-viewer |app.main |) None
                assert= (app.schema/build-viewer-def-url |calcit-lang/calcit-error-viewer "|  " "|  ") None
            %{} 'TestEntry (:name |special-chars-encoding)
              :code $ quote $ do
                assert= (app.schema/build-viewer-def-url |calcit-lang/calcit |app.main |main!)
                  Some |https://repo.calcit-lang.org/calcit-viewer/?repo=calcit-lang/calcit&ns=app.main&def=main%21
                assert= (app.schema/build-viewer-def-url |calcit-lang/calcit |app.util |empty?)
                  Some |https://repo.calcit-lang.org/calcit-viewer/?repo=calcit-lang/calcit&ns=app.util&def=empty%3F
                assert= (app.schema/build-viewer-def-url |calcit-lang/calcit |calcit.core |/)
                  Some |https://repo.calcit-lang.org/calcit-viewer/?repo=calcit-lang/calcit&ns=calcit.core&def=%2F
                assert= (app.schema/build-viewer-def-url |calcit-lang/calcit |app.ns |a/b&c=d)
                  Some |https://repo.calcit-lang.org/calcit-viewer/?repo=calcit-lang/calcit&ns=app.ns&def=a%2Fb%26c%3Dd
        'build-viewer-entry-url $ %{} 'CodeEntry
          :code $ quote $ defn build-viewer-entry-url (repo entry)
            match (split-frame-def entry)
              (:some pair)
                build-viewer-def-url repo
                  .unwrap-or (first pair) |
                  .unwrap-or (last pair) |
              (:none) None
          :schema $ quote $ Fn String String
            -> $ Option String
          :tests $ [] $ %{} 'TestEntry (:name |qualified-and-unqualified-entries)
            :code $ quote $ do
              assert= (app.schema/build-viewer-entry-url |calcit-lang/calcit-error-viewer |app.main/main!)
                Some |https://repo.calcit-lang.org/calcit-viewer/?repo=calcit-lang/calcit-error-viewer&ns=app.main&def=main%21
              assert= (app.schema/build-viewer-entry-url |calcit-lang/calcit |calcit.core//)
                Some |https://repo.calcit-lang.org/calcit-viewer/?repo=calcit-lang/calcit&ns=calcit.core&def=%2F
              assert= (app.schema/build-viewer-entry-url |calcit-lang/calcit |fixture) None
              assert= (app.schema/build-viewer-entry-url |calcit-lang/calcit |) None
        'decode-op $ %{} 'CodeEntry
          :doc "|Decode a local nominal operation or the anonymous state event emitted by Alerts."
          :code $ quote $ defn decode-op (raw)
            if (enum? raw)
              if
                = (enum-definition raw) (Some Op)
                Some $ unsafe-coerce raw Op
                match raw
                  (:states cursor data)
                    Some $ Op :states
                      decode-map-as cursor $ List respo.schema/CoordKey
                      respo.schema/state-value data
                  _ None
              raise "|Expected Enum operation"
          :schema $ quote $ Fn Input
            -> $ Option Op
            :generics Input
            :features :erased-cache
            :open :decode
        'encode-char-code $ %{} 'CodeEntry
          :code $ quote $ defn encode-char-code (c code)
            cond
                unreserved-char-code? code
                , c
              (< code 128) (percent-encode-byte code)
              (< code 2048)
                str
                  percent-encode-byte $ bit-or 192 $ bit-shr code 6
                  percent-encode-byte $ bit-or 128 $ bit-and code 63
              (< code 65536)
                str
                  percent-encode-byte $ bit-or 224 $ bit-shr code 12
                  percent-encode-byte $ bit-or 128 $ bit-and (bit-shr code 6) 63
                  percent-encode-byte $ bit-or 128 $ bit-and code 63
              true $ str
                percent-encode-byte $ bit-or 240 $ bit-shr code 18
                percent-encode-byte $ bit-or 128 $ bit-and (bit-shr code 12) 63
                percent-encode-byte $ bit-or 128 $ bit-and (bit-shr code 6) 63
                percent-encode-byte $ bit-or 128 $ bit-and code 63
          :schema $ quote $ Fn String Number (-> String)
        'encode-uri-component $ %{} 'CodeEntry
          :code $ quote $ defn encode-uri-component (text)
            .join-string
              map (.chars text)
                fn (c)
                  encode-char-code c $ get-char-code c
              , |
          :schema $ quote $ Fn String (-> String)
        'hex-digit $ %{} 'CodeEntry
          :code $ quote $ defn hex-digit (n)
            .unwrap-or (get |0123456789ABCDEF n) |0
          :schema $ quote $ Fn Number (-> String)
        'normalize-viewer-repo $ %{} 'CodeEntry
          :code $ quote $ defn normalize-viewer-repo (raw)
            let
                trimmed $ trim raw
                without-host $ cond
                    starts-with? trimmed |https://github.com/
                    strip-prefix trimmed |https://github.com/
                  (starts-with? trimmed |http://github.com/) (strip-prefix trimmed |http://github.com/)
                  (starts-with? trimmed |github.com/) (strip-prefix trimmed |github.com/)
                  true trimmed
                without-query $ match (split-once without-host |?)
                  (:some pair)
                    .unwrap-or (first pair) |
                  (:none) without-host
                without-hash $ match (split-once without-query |#)
                  (:some pair)
                    .unwrap-or (first pair) |
                  (:none) without-query
                cleaned $ trim without-hash |/
              match (split-once cleaned |/)
                (:some pair)
                  let
                      owner $ trim $ .unwrap-or (first pair) |
                      rest-path $ .unwrap-or (last pair) |
                      repo-segment $ match (split-once rest-path |/)
                        (:some seg-pair)
                          .unwrap-or (first seg-pair) |
                        (:none) rest-path
                      repo-name $ trim $ strip-suffix repo-segment |.git
                    if
                      or (empty? owner) (empty? repo-name)
                      , None $ Some $ str owner |/ repo-name
                (:none) None
          :schema $ quote $ Fn String
            -> $ Option String
        'parse-error-text $ %{} 'CodeEntry
          :code $ quote $ defn parse-error-text (text)
            match
              try-parse-cirru-edn-as text $ Map Tag RawErrorField
              (:ok raw)
                match (try-decode-map-as raw app.schema/ErrorData)
                  (:ok data) (Result :ok data)
                  (:err error)
                    Result :err $ str "|Invalid error data: " error
              (:err error)
                Result :err $ str "|Invalid error data: " error
          :schema $ quote $ Fn String
            -> $ Result ErrorData String
        'percent-encode-byte $ %{} 'CodeEntry
          :code $ quote $ defn percent-encode-byte (b)
            str |%
              hex-digit $ bit-and (bit-shr b 4) 15
              hex-digit $ bit-and b 15
          :schema $ quote $ Fn Number (-> String)
        'split-frame-def $ %{} 'CodeEntry
          :code $ quote $ defn split-frame-def (entry)
            match (split-once entry |/)
              (:some pair)
                let
                    ns $ trim $ .unwrap-or (first pair) |
                    def-name $ trim $ .unwrap-or (last pair) |
                  if
                    or (empty? ns) (empty? def-name)
                    , None $ Some $ [] ns def-name
              (:none) None
          :schema $ quote $ Fn String
            -> $ Option $ Tuple String String
        'store $ %{} 'CodeEntry
          :code $ quote $ def store
            Store :error-data None :show-core? true :cirru? false :repo | :states $ {} $ :cursor ([])
          :schema $ quote Store
        'unreserved-char-code? $ %{} 'CodeEntry
          :code $ quote $ defn unreserved-char-code? (code)
            or
              and (>= code 65) (<= code 90)
              and (>= code 97) (<= code 122)
              and (>= code 48) (<= code 57)
              = code 45
              = code 46
              = code 95
              = code 126
          :schema $ quote $ Fn Number (-> Bool)
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.schema
    'app.updater $ %{} 'FileEntry
      :defs $ {} $ 'updater
        %{} 'CodeEntry
          :code $ quote $ defn updater (store op op-id op-time)
            match op
              (:states cursor s)
                assoc store :states $ update-state-map (:states store) cursor s
              (:set-error e)
                assoc store :error-data $ Some e
              (:set-repo repo) (assoc store :repo repo)
              (:toggle-core) (update store :show-core? not)
              (:toggle-cirru) (update store :cirru? not)
          :schema $ quote $ Fn schema/Store schema/Op String Number (-> schema/Store)
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.updater $ :require
          respo.cursor :refer $ update-state-map
          app.schema :as schema
