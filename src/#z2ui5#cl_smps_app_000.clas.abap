" @keywords overview launchpad index start nav_app_call popover all samples
" @summary every sample in this repository, grouped by what it needs from the system
"! <p class="shorttext synchronized">Overview - All Samples in This Repository</p>
"! The entry point of this repository: every sample of every package in one
"! list, one press away. Start it with ?app_start=z2ui5_cl_smps_app_000.
"!
"! The Open button of a row starts its sample in a NEW BROWSER TAB, so the
"! overview stays where it is and several samples can run side by side. That
"! is a pure frontend action: the row carries the finished ?app_start= URL of
"! its class and the button is wired with follow_up_action( ), which opens the
"! tab inside the click handler without a roundtrip - a window.open( ) from a
"! server response would be swallowed by the popup blocker.
"!
"! Every sample is referenced BY NAME and looked up at runtime, never with a
"! NEW z2ui5_cl_smps_app_&lt;no&gt;( ). A static reference would compile the whole
"! repository into this one class, and this class has to survive the two
"! cases where that is exactly what must not happen:
"!
"!   - a package the system cannot activate. src/05 needs RAP business
"!     events, src/07 needs on-premise APC - on a release or a stack without
"!     them the classes stay inactive, and a static reference would take the
"!     overview down with them instead of listing them as unavailable.
"!   - a package that is not installed at all, because the system only got
"!     part of this repository.
"!
"! Every class name is written WITHOUT its z2ui5_ prefix: own_prefix( ) puts
"! the installation's in front at runtime. The namespace rename (npm run
"! rename) rewrites references but never a literal, so a literal
"! Z2UI5_CL_SMPS_APP_315 would look up the ORIGINAL class in a renamed
"! installation - and scripts/rename.mjs refuses it.
"!
"! So the list is complete no matter what is on the system: what is there
"! opens, what is missing says so in its Status column and keeps its Open
"! button disabled. The price is that a renamed class no longer breaks the
"! build - the CI check `npm run check:overview` covers that instead.
"!
"! The page has no header of its own: render_header( ) puts a Bar into its
"! customHeader, with the back button and the title on the left and the SHARED
"! OVERVIEW HEADER of the abap2UI5 family on the right - one core:Icon per
"! sample repository, then, set apart by a wider gap, the documentation and
"! this repository. It answers the same question per icon, and for the same reason:
"! a sibling repository is installed on its own, so an installed overview app
"! is entered with nav_app_call( ) and a missing one opens a popover saying it
"! has to be installed first, with the link to its repository. Keep it in sync
"! with the copies in abap2UI5/samples and abap2UI5/samples-controls.
CLASS /z2ui5/cl_smps_app_000 DEFINITION PUBLIC.

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_app.

    TYPES:
      BEGIN OF ty_s_sample,
        no        TYPE string,
        title     TYPE string,
        detail    TYPE string,
        classname TYPE string,
        "! the app URL of CLASSNAME - the frontend opens it in a new tab
        url       TYPE string,
        "! the class answered to CREATE OBJECT, so the sample can be started
        installed TYPE abap_bool,
        "! empty while INSTALLED - only the missing rows explain themselves
        status    TYPE string,
        state     TYPE string,
      END OF ty_s_sample.
    TYPES ty_t_sample TYPE STANDARD TABLE OF ty_s_sample WITH DEFAULT KEY.

    "! one table per package - the order is the reading order of the README
    DATA t_odata     TYPE ty_t_sample.
    DATA t_smart     TYPE ty_t_sample.
    DATA t_rap       TYPE ty_t_sample.
    DATA t_draft     TYPE ty_t_sample.
    DATA t_events    TYPE ty_t_sample.
    DATA t_stateful  TYPE ty_t_sample.
    DATA t_websocket TYPE ty_t_sample.
    DATA t_mime      TYPE ty_t_sample.
    DATA t_launchpad TYPE ty_t_sample.
    DATA t_ai        TYPE ty_t_sample.
    DATA t_upload    TYPE ty_t_sample.
    DATA t_actions   TYPE ty_t_sample.
    DATA t_office    TYPE ty_t_sample.
    DATA t_forms     TYPE ty_t_sample.

  PROTECTED SECTION.
    DATA client TYPE REF TO /z2ui5/if_client.

    "! at least one of the demo data classes is on the system, so the
    "! Regenerate Demo Data button has something to call
    DATA demo_data_installed TYPE abap_bool.

    CONSTANTS:
      "! sap.ui.core.IconColor knows no blue - Positive, Critical, Negative and
      "! Neutral are the semantic four - so the interactive icons of the header
      "! carry the accent of the sap_horizon theme as a plain CSS colour, and the
      "! one that leads nowhere keeps the semantic grey
      BEGIN OF cs_color,
        active   TYPE string VALUE `#0064D9` ##NO_TEXT,
        inactive TYPE string VALUE `Neutral` ##NO_TEXT,
      END OF cs_color.

    CONSTANTS:
      "! the backend events of this app - not named cs_event, which is the
      "! client's own constant for the FRONTEND actions (client->cs_event-...),
      "! so that a reader does not take one for the other
      BEGIN OF cs_backend_event,
        regenerate TYPE string VALUE `REGENERATE` ##NO_TEXT,
        confirmed  TYPE string VALUE `REGENERATE_CONFIRMED` ##NO_TEXT,
        nav        TYPE string VALUE `NAV_APP` ##NO_TEXT,
        install    TYPE string VALUE `INSTALL` ##NO_TEXT,
      END OF cs_backend_event.

    CONSTANTS:
      "! the overview apps of the abap2UI5 family, in the order the shared header
      "! renders them - each repository is installed on its own, so the header
      "! asks per entry whether its overview app is on THIS system
      BEGIN OF cs_overview,
        samples      TYPE string VALUE `cl_smp_app_000` ##NO_TEXT,
        "! the overview app of samples before its rename - an installation that
        "! predates it still answers to this name
        samples_old  TYPE string VALUE `cl_demo_app_g00` ##NO_TEXT,
        controls     TYPE string VALUE `cl_smpc_app_000` ##NO_TEXT,
        "! the overview app of samples-controls before its 2026-08 rename to
        "! the three-digit number scheme - an installation that predates it
        "! still answers to this name (the dmo-era name is older still and no
        "! longer tried)
        controls_old TYPE string VALUE `cl_smpc_app_overview` ##NO_TEXT,
        stack        TYPE string VALUE `cl_smps_app_000` ##NO_TEXT,
      END OF cs_overview.

    CONSTANTS:
      BEGIN OF cs_url,
        docs      TYPE string VALUE `https://abap2UI5.org` ##NO_TEXT,
        samples   TYPE string VALUE `https://github.com/abap2UI5/samples` ##NO_TEXT,
        controls  TYPE string VALUE `https://github.com/abap2UI5/samples-controls` ##NO_TEXT,
        stack     TYPE string VALUE `https://github.com/abap2UI5/samples-stack` ##NO_TEXT,
      END OF cs_url.

    CONSTANTS:
      "! the demo data of the RAP packages - called by name for the same
      "! reason the samples are, see the class documentation
      BEGIN OF cs_class,
        data_trv TYPE string VALUE `CL_SMPS_DATA_TRV` ##NO_TEXT,
        data_trd TYPE string VALUE `CL_SMPS_DATA_TRD` ##NO_TEXT,
        data_req TYPE string VALUE `CL_SMPS_DATA_REQ` ##NO_TEXT,
      END OF cs_class.

    METHODS on_event.
    METHODS view_display.
    METHODS model_init.

    "! The header every abap2UI5 overview app shares: one icon button per
    "! sample repository - it jumps into that repository's overview app when
    "! the app is on this system and says how to install it when it is not -
    "! followed by a wider gap and what leaves the system, the documentation
    "! and this repository. Exactly one entry is inactive: the repository you
    "! are looking at, there is nowhere to go from it. Keep it in sync with the
    "! copies in abap2UI5/samples and abap2UI5/samples-controls.
    METHODS render_header
      IMPORTING
        page  TYPE REF TO /z2ui5/cl_ui5_view_builder
        title TYPE string.

    "! A repository that is not on this system stays clickable and says what is
    "! missing - a popover on the icon that was pressed, with the GitHub link
    "! to install it from.
    METHODS install_display
      IMPORTING
        anchor TYPE string
        href   TYPE string
        name   TYPE string.

    "! @parameter name | the entry's name - the tooltip opens with it and the
    "! popover of an uninstalled repository is titled after it
    "! @parameter class_old | the overview app's PREVIOUS name, tried when
    "! CLASS is not on the system: a repository that renamed its overview app
    "! is installed under both names in the wild for a while
    "! @parameter group_start | this entry opens a new group of the header row,
    "! so it carries the wider margin that sets the groups apart - see
    "! render_header( )
    METHODS header_button
      IMPORTING
        toolbar     TYPE REF TO /z2ui5/cl_ui5_view_builder
        icon        TYPE string
        name        TYPE string
        descr       TYPE string
        href        TYPE string
        class       TYPE string OPTIONAL
        class_old   TYPE string OPTIONAL
        here        TYPE abap_bool DEFAULT abap_false
        group_start TYPE abap_bool DEFAULT abap_false.

    "! the press wire of a button whose target is EXTERNAL: a Button carries no
    "! href, and cs_event-open_new_tab is same-origin only, so the new tab is
    "! opened by the URLHELPER frontend action - client-side, inside the click
    "! handler, which is what keeps the popup blocker quiet
    METHODS open_url
      IMPORTING
        href          TYPE string
      RETURNING
        VALUE(result) TYPE string.

    "! one package each - same markup, different binding
    "! @parameter branch | the generated abapGit branch that carries the
    "! package alone - named in the panel once a row of it is not on this
    "! system, so the reader knows what to pull; npm run check:overview
    "! keeps the names in step with .github/packages.json
    "! @parameter samples | the rows ITEMS binds, read for that decision
    METHODS render_package
      IMPORTING
        page    TYPE REF TO /z2ui5/cl_ui5_view_builder
        title   TYPE string
        hint    TYPE string
        branch  TYPE string
        samples TYPE ty_t_sample
        items   TYPE string.

    "! one row of a list, including the runtime lookup of CLASSNAME
    METHODS sample
      IMPORTING
        no            TYPE string
        title         TYPE string
        detail        TYPE string
        classname     TYPE string
      RETURNING
        VALUE(result) TYPE ty_s_sample.

    "! is the class on this system and instantiable? The framework asks the
    "! same question the same way when you type a class name into its start
    "! page - an inactive or absent class raises, it does not return a flag.
    "! This is the question a SAMPLE ROW asks: its Open button starts that very
    "! class, so "can it be created" is exactly what the row reports.
    METHODS class_check_installed
      IMPORTING
        val           TYPE string
      RETURNING
        VALUE(result) TYPE abap_bool.

    "! is the class ON this system - the question the shared HEADER asks about
    "! a sibling repository, and deliberately a smaller one than
    "! class_check_installed( ), see there.
    METHODS class_check_exists
      IMPORTING
        val           TYPE string
      RETURNING
        VALUE(result) TYPE abap_bool.

    "! the prefix this installation's classes carry - z2ui5_, or the name it
    "! was renamed to
    METHODS own_prefix
      RETURNING
        VALUE(result) TYPE string.

    "! calls DATA_RESET on one of the demo data classes - empty if the class is
    "! absent, the error text if the reset itself failed
    METHODS data_reset
      IMPORTING
        classname     TYPE string
      RETURNING
        VALUE(result) TYPE string.

  PRIVATE SECTION.

    " The url of a sample, built here rather than borrowed. The overview ships
    " on every generated package branch while src/00 travels only with the
    " packages that name it in .github/packages.json, so calling
    " z2ui5_cl_smps_context would leave every other branch with an overview
    " that does not activate. The framework has the same helper, but in its
    " vendored utility package (src/00/03) - not released API, "renamed and
    " restructured without notice", and the linter says so. Which leaves
    " carrying it: three short methods, and the class owes nothing to anyone.
    TYPES:
      BEGIN OF ty_s_param,
        n TYPE string,
        v TYPE string,
      END OF ty_s_param.
    TYPES ty_t_param TYPE STANDARD TABLE OF ty_s_param WITH DEFAULT KEY.

    "! the address of a sample: the url of the running overview with app_start
    "! exchanged, so the tab that opens lands on the same ICF node with the
    "! same parameters
    METHODS app_get_url
      IMPORTING
        classname     TYPE clike
        origin        TYPE clike
        pathname      TYPE clike
        search        TYPE clike
        hash          TYPE clike OPTIONAL
      RETURNING
        VALUE(result) TYPE string.

    METHODS url_param_get_tab
      IMPORTING
        val              TYPE clike
      RETURNING
        VALUE(rt_params) TYPE ty_t_param.

    METHODS url_param_create_url
      IMPORTING
        t_params      TYPE ty_t_param
      RETURNING
        VALUE(result) TYPE string.

ENDCLASS.


CLASS /z2ui5/cl_smps_app_000 IMPLEMENTATION.

  METHOD /z2ui5/if_app~main.

    me->client = client.
    IF client->check_on_init( ) IS NOT INITIAL.
      model_init( ).
      view_display( ).
    ELSEIF client->check_on_event( ) IS NOT INITIAL.
      on_event( ).
    ELSEIF client->check_on_navigated( ) IS NOT INITIAL.
      " a sample the user left with the back button lands here - without
      " this branch the overview would come back blank
      view_display( ).
    ENDIF.

  ENDMETHOD.


  METHOD on_event.

    DATA li_app TYPE REF TO /z2ui5/if_app.
        DATA text TYPE string.
        DATA text_draft TYPE string.
        DATA text_actions TYPE string.
        DATA classname TYPE string.
            DATA error TYPE REF TO cx_root.

    CASE client->get_event( ).

      WHEN cs_backend_event-regenerate.

        " the reset deletes for every user of the client, not only for whoever
        " pressed - so the press asks first. The box raises its onclose event
        " with the button as the first argument.
        client->message_box_display(
            text    = `This deletes the demo data of the RAP packages - every travel, every draft and every request ` &&
                      `that is not approved, of every user - and creates the demo set again.`
            type    = `confirm`
            title   = `Regenerate Demo Data`
            onclose = cs_backend_event-confirmed ).

      WHEN cs_backend_event-confirmed.

        IF client->get_event_arg( ) <> `OK`.
          RETURN.
        ENDIF.

        " every business object at once - the samples of src/03 run against
        " the travel without draft, those of src/04 against the draft enabled
        " one, those of src/12 against the request, and an empty table is the
        " most common reason a sample looks broken. data_reset( ) deletes
        " first, so the travel ids stay 1, 2, 3. The answers read alike, so
        " each one says which package it is from.
        text = data_reset( own_prefix( ) && cs_class-data_trv ).
        IF text IS NOT INITIAL.
          text = |RAP: { text }|.
        ENDIF.
        text_draft = data_reset( own_prefix( ) && cs_class-data_trd ).
        IF text_draft IS NOT INITIAL.
          text = condense( |{ text } RAP with Draft: { text_draft }| ).
        ENDIF.
        text_actions = data_reset( own_prefix( ) && cs_class-data_req ).
        IF text_actions IS NOT INITIAL.
          text = condense( |{ text } RAP Actions: { text_actions }| ).
        ENDIF.
        IF text IS INITIAL.
          text = `No demo data on this system - none of the RAP packages is installed`.
        ENDIF.
        " a box, not a toast: up to three answers, and one of them may say what
        " a business object refused - that must not be gone after three seconds
        client->message_box_display( text  = text
                                     title = `Regenerate Demo Data` ).

      WHEN cs_backend_event-install.

        " a header icon whose repository is not on this system - the icon's id,
        " GitHub URL and repository name travel as the event arguments
        install_display( anchor = client->get_event_arg( )
                         href   = client->get_event_arg( 2 )
                         name   = client->get_event_arg( 3 ) ).

      WHEN cs_backend_event-nav.

        " a header button whose target overview app is on this system - the
        " class travels as the event argument and is resolved here, for the
        " same reason the samples are (see the class documentation)
        " it comes back from the browser, so only the overview apps this header
        " offers are created - never whatever name a request carries
        classname = to_upper( client->get_event_arg( ) ).
        IF classname <> to_upper( own_prefix( ) && cs_overview-samples )
            AND classname <> to_upper( own_prefix( ) && cs_overview-samples_old )
            AND classname <> to_upper( own_prefix( ) && cs_overview-controls )
            AND classname <> to_upper( own_prefix( ) && cs_overview-controls_old ).
          RETURN.
        ENDIF.
        TRY.
            CREATE OBJECT li_app TYPE (classname).
            client->nav_app_call( li_app ).

          CATCH cx_root INTO error.
            " a press that does nothing at all is the worst answer this header
            " can give, and it is what the silent catch here used to produce.
            " Only the running system knows why the overview app of the other
            " repository did not start, so let it say so.
            client->message_box_display( text = |{ classname }: { error->get_text( ) }| type = `error` ).
        ENDTRY.

    ENDCASE.

  ENDMETHOD.


  METHOD view_display.

    DATA view TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA page TYPE REF TO /z2ui5/cl_ui5_view_builder.
    view = /z2ui5/cl_ui5_view_builder=>factory( ).

    page = view->ele( n = `View` ns = `mvc`
        )->a( n = `xmlns`        v = `sap.m`
        )->a( n = `xmlns:mvc`    v = `sap.ui.core.mvc`
        )->a( n = `xmlns:core`   v = `sap.ui.core`
        )->a( n = `displayBlock` v = `true`
        )->a( n = `height`       v = `100%`
        )->ele( `Shell`
            )->ele( `Page`
                )->a( n = `class` v = `sapUiContentPadding` ).

    " title and back button come with the custom header (render_header), not
    " with the page - a Page renders either its own header or a custom one
    render_header( page = page title = `abap2UI5 - samples-stack - 00 Overview` ).

    page->tag( `MessageStrip`
        )->a( n = `text`     v = `Every sample of this repository, one package per section - Open starts it ` &&
                                 `in a new browser tab. A row whose Status says so is not on this system: ` &&
                                 `either the package was not installed, or the release cannot activate it. ` &&
                                 `Everything else runs. The RAP sections need data - press Regenerate Demo ` &&
                                 `Data above if their samples look empty.`
        )->a( n = `showIcon` v = `true`
        )->a( n = `class`    v = `sapUiSmallMarginBottom` ).

    render_package( page    = page
                    title   = `01 - OData`
                    hint    = `bind a table to an OData V2 model - needs an activated OData V2 service`
                    branch  = `01-odata`
                    samples = t_odata
                    items   = client->_bind( t_odata ) ).

    render_package( page    = page
                    title   = `02 - Smart Controls`
                    hint    = `sap.ui.comp driven by OData metadata - needs SAPUI5 and an activated Gateway service`
                    branch  = `02-smart-controls`
                    samples = t_smart
                    items   = client->_bind( t_smart ) ).

    render_package( page    = page
                    title   = `03 - RAP`
                    hint    = `one EML statement per sample on Z2UI5_R_SMPS_TRV - the business object ships with the package`
                    branch  = `03-rap`
                    samples = t_rap
                    items   = client->_bind( t_rap ) ).

    render_package( page    = page
                    title   = `04 - RAP with Draft`
                    hint    = `Z2UI5_R_SMPS_TRD - start at 006, it carries the trick the other four reuse`
                    branch  = `04-rap-draft`
                    samples = t_draft
                    items   = client->_bind( t_draft ) ).

    render_package( page    = page
                    title   = `05 - Business Events`
                    hint    = `needs a release that already carries RAP business events - open both samples side by side`
                    branch  = `05-business-events`
                    samples = t_events
                    items   = client->_bind( t_events ) ).

    render_package( page    = page
                    title   = `06 - Stateful Sessions / Locks`
                    hint    = `ABAP Standard (on-premise) - keep SM12 open next to the browser and start with 486`
                    branch  = `06-stateful-locks`
                    samples = t_stateful
                    items   = client->_bind( t_stateful ) ).

    render_package( page    = page
                    title   = `07 - AMC/APC`
                    hint    = `on-premise WebSockets - activate the ICF node /sap/bc/apc/sap/z2ui5_apc_smp_2`
                    branch  = `07-amc-apc`
                    samples = t_websocket
                    items   = client->_bind( t_websocket ) ).

    render_package( page    = page
                    title   = `08 - MIME Play Audio`
                    hint    = `activate the ICF service /SAP/PUBLIC/BC/ABAP/mime_demo`
                    branch  = `08-mime`
                    samples = t_mime
                    items   = client->_bind( t_mime ) ).

    render_package( page    = page
                    title   = `09 - Launchpad`
                    hint    = `these show what the shell adds - start them from a launchpad tile, not from here`
                    branch  = `09-launchpad`
                    samples = t_launchpad
                    items   = client->_bind( t_launchpad ) ).

    render_package( page    = page
                    title   = `10 - AI / LLM`
                    hint    = `a language model over HTTPS - set up the provider in the settings first, then chat or summarize`
                    branch  = `10-ai-llm`
                    samples = t_ai
                    items   = client->_bind( t_ai ) ).

    render_package( page    = page
                    title   = `11 - RAP File Upload`
                    hint    = `a file into a business object through a deep action parameter - needs ABAP Platform 2025 or a current cloud release`
                    branch  = `11-rap-file-upload`
                    samples = t_upload
                    items   = client->_bind( t_upload ) ).

    render_package( page    = page
                    title   = `12 - RAP Actions & Permissions`
                    hint    = `feature control, parameters, factory actions, defaults, projections on Z2UI5_R_SMPS_REQ - the business object ships with the package`
                    branch  = `12-rap-actions`
                    samples = t_actions
                    items   = client->_bind( t_actions ) ).

    render_package( page    = page
                    title   = `13 - Excel & E-Mail`
                    hint    = `read and write .xlsx with the XCO library, send it by mail - the mail sample needs outbound mail configured`
                    branch  = `13-excel-email`
                    samples = t_office
                    items   = client->_bind( t_office ) ).

    render_package( page    = page
                    title   = `14 - Adobe Forms`
                    hint    = `on-premise - needs Adobe Document Services configured for the system`
                    branch  = `14-adobe-forms`
                    samples = t_forms
                    items   = client->_bind( t_forms ) ).

    client->view_display( view->stringify( ) ).

  ENDMETHOD.


  METHOD render_header.

    " ONLY INLINE CONTROLS BELONG INTO A sap.m.Bar. Its content containers
    " became flex boxes only after 1.71: on the oldest release abap2UI5
    " supports, .sapMBarLeft/.sapMBarRight are plain absolutely positioned
    " blocks that lay their children out in normal flow, so a block-level
    " child - a ToolbarSpacer or a ToolbarSeparator, both of which render a
    " <div> - starts a new line, and everything from that line on is cut away
    " by the overflow:hidden the container carries at the bar's height of
    " 3rem. This row used to put a ToolbarSeparator between its groups, which
    " on 1.71 swallowed every icon behind the first one; the gap now rides on
    " the first icon of each group (group_start).
    DATA bar TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA left TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA right TYPE REF TO /z2ui5/cl_ui5_view_builder.
    bar = page->ele( `customHeader`
        )->ele( `Bar` ).

    " left: what the stock page header would render on its own
    left = bar->ele( `contentLeft` ).

    left->tag( `Button`
        )->a( n = `icon`    v = `sap-icon://nav-back`
        )->a( n = `type`    v = `Transparent`
        )->a( n = `tooltip` v = `Back`
        )->a( n = `visible` b = client->check_app_prev_stack( )
        )->a( n = `press`   v = client->_event_nav_app_leave( ) ).

    left->tag( `Title`
        )->a( n = `text`  t = title
        )->a( n = `level` v = `H2` ).

    right = bar->ele( `contentRight` ).

    " this repository's own action first - it fills the tables the RAP samples
    " read, and it is hidden outright when no package with demo data is installed
    right->tag( `Button`
        )->a( n = `text`    v = `Regenerate Demo Data`
        )->a( n = `icon`    v = `sap-icon://refresh`
        " it deletes before it creates - say so before the press, not after
        )->a( n = `tooltip` v = `Deletes the demo data of the RAP packages, drafts and requests included, and creates it again`
        )->a( n = `type`    v = `Transparent`
        )->a( n = `visible` b = demo_data_installed
        )->a( n = `press`   v = client->_event( cs_backend_event-regenerate ) ).

    " then the sample repositories of the abap2UI5 family, one icon each ...
    header_button( toolbar     = right
                   icon        = `sap-icon://lightbulb`
                   name        = `Samples`
                   descr       = `binding, events, popups, tables and much more`
                   class       = cs_overview-samples
                   class_old   = cs_overview-samples_old
                   href        = cs_url-samples
                   group_start = abap_true ).

    header_button( toolbar   = right
                   icon      = `sap-icon://palette`
                   name      = `Control Samples`
                   descr     = `the UI5 Demo Kit, rebuilt with abap2UI5`
                   class     = cs_overview-controls
                   class_old = cs_overview-controls_old
                   href      = cs_url-controls ).

    header_button( toolbar = right
                   icon    = `sap-icon://database`
                   name    = `Stack Samples`
                   descr   = `OData, RAP, WebSockets and the Fiori Launchpad`
                   class   = cs_overview-stack
                   href    = cs_url-stack
                   here    = abap_true ).

    " ... and then, set apart by a wider gap, the two entries that leave the
    " system: the three icons above open an app, these open a site
    header_button( toolbar     = right
                   icon        = `sap-icon://learning-assistant`
                   name        = `Documentation`
                   descr       = `guides, tutorials and the API reference`
                   href        = cs_url-docs
                   group_start = abap_true ).

    " not source-code: in the shared header that icon is reserved for the
    " per-sample source links the overviews render in their lists
    header_button( toolbar = right
                   icon    = `sap-icon://globe`
                   name    = `GitHub`
                   descr   = `the source code of this repository`
                   href    = cs_url-stack ).

  ENDMETHOD.


  METHOD install_display.

    DATA info TYPE REF TO /z2ui5/cl_ui5_view_builder.
    info = /z2ui5/cl_ui5_view_builder=>factory( ).

    info->ele( n = `FragmentDefinition` ns = `core`
        )->a( n = `xmlns`      v = `sap.m`
        )->a( n = `xmlns:core` v = `sap.ui.core`

        )->ele( `Popover`
            )->a( n = `title`        t = |{ name } - not installed|
            )->a( n = `placement`    v = `Bottom`
            )->a( n = `contentWidth` v = `26rem`

            )->ele( `VBox`
                )->a( n = `class` v = `sapUiContentPadding`

                )->tag( `Text`
                    )->a( n = `text` t = |This system does not have { name } installed, so there is no app to | &&
                                         |jump to. Install the repository with abapGit, then this icon opens it right here.|
                )->tag( `Link`
                    )->a( n = `text`   v = href
                    )->a( n = `href`   v = href
                    )->a( n = `target` v = `_blank`
                    )->a( n = `class`  v = `sapUiSmallMarginTop` ).

    client->popover_display( xml = info->stringify( ) by_id = anchor ).

  ENDMETHOD.


  METHOD header_button.

    DATA target TYPE string.
    DATA hint   TYPE string.
    DATA color  TYPE string.

    DATA tooltip TYPE string.
    DATA temp1 TYPE string.
    DATA app LIKE temp1.
    DATA temp2 TYPE string.
    DATA app_old LIKE temp2.
    DATA temp3 TYPE string.
    DATA css_class LIKE temp3.
      DATA temp4 TYPE string_table.
      DATA temp5 TYPE string.
    tooltip = |{ name } - { descr }|.
    " cs_overview names the apps without the installation's prefix
    IF class IS NOT INITIAL.
      temp1 = own_prefix( ) && class.
    ELSE.
      CLEAR temp1.
    ENDIF.
    app = temp1.
    IF class_old IS NOT INITIAL.
      temp2 = own_prefix( ) && class_old.
    ELSE.
      CLEAR temp2.
    ENDIF.
    app_old = temp2.

    IF here = abap_true.

      " where you are: the entry stays, so every overview shows the same row,
      " but there is nowhere to go - and no press
      hint  = |{ tooltip } - you are here|.
      color = cs_color-inactive.

    ELSE.

      color = cs_color-active.

      " class_check_exists, not class_check_installed: the header asks whether
      " the sibling repository is ON this system, and instantiating its
      " overview app answers something much bigger - see the method.
      " to_upper: the repository stores class names in upper case, while the
      " constants above follow this repository's lower-case spelling of them
      IF app IS NOT INITIAL AND class_check_exists( to_upper( app ) ) = abap_true.
        target = app.
      ELSEIF app_old IS NOT INITIAL AND class_check_exists( to_upper( app_old ) ) = abap_true.
        target = app_old.
      ENDIF.

      IF target IS INITIAL AND class IS NOT INITIAL.
        hint = |{ tooltip } - not installed on this system|.
      ELSE.
        hint = tooltip.
      ENDIF.

    ENDIF.

    " a core:Icon, not a Button: on 1.71 a Button cannot carry a colour - the
    " coloured sap.m.ButtonType values (Critical, Neutral, ...) are 1.73+ - and
    " the colour is what separates the active entries from the ONE inactive
    " one, the overview you are already in. Everything else is active, whether
    " its repository is on this system or not.
    " The wider begin margin is what sets a new group of the row apart - a
    " margin rather than a separator control, see render_header( )
    IF group_start = abap_true.
      temp3 = `sapUiMediumMarginBegin sapUiTinyMarginEnd`.
    ELSE.
      temp3 = `sapUiTinyMarginBeginEnd`.
    ENDIF.
    css_class = temp3.

    toolbar->tag( n = `Icon` ns = `core`
        )->a( n = `src`     t = icon
        )->a( n = `size`    v = `1.125rem`
        )->a( n = `class`   t = css_class
        )->a( n = `tooltip` t = hint ).

    " a( ) writes on the element just added, and an EMPTY attribute would be
    " rendered as one - id="" is not a control id, color="" is not a valid
    " IconColor and press="" is not a handler, so the three optional ones are
    " added only when they carry something. The documentation and GitHub
    " entries have no class, and the entry you are standing on has no press.
    " The id is what install_display( ) anchors its popover to. It is CLASS as
    " cs_overview spells it, without the prefix: in an installation renamed
    " into a namespace the full name is /abc/cl_smp_app_000, and UI5 refuses an
    " id with a slash - the whole overview would not open
    IF class IS NOT INITIAL.
      toolbar->a( n = `id` t = class ).
    ENDIF.

    IF color IS NOT INITIAL.
      toolbar->a( n = `color` t = color ).
    ENDIF.

    " the press is written at the control, not held in a variable first - a
    " captured client->_event( ) is a runtime value to the abap2UI5 linter,
    " which then drops the attribute from the view it checks. One a( ) with a
    " COND rather than one per branch: the linter reads the branches of an IF
    " as one sequence, and would see the press set three times
    IF here = abap_false.
      CLEAR temp4.
      INSERT class INTO TABLE temp4.
      INSERT href INTO TABLE temp4.
      INSERT name INTO TABLE temp4.
      IF target IS NOT INITIAL.
        temp5 = client->_event( val = cs_backend_event-nav arg = target ).
      ELSEIF class IS INITIAL.
        temp5 = open_url( href ).
      ELSE.
        temp5 = client->_event( val = cs_backend_event-install
t_arg = temp4 ).
      ENDIF.
      toolbar->a( n = `press`
                  v = temp5 ).
    ENDIF.

  ENDMETHOD.


  METHOD open_url.

    " REDIRECT takes a { URL, NEW_WINDOW } object literal - NEW_WINDOW true is
    " what target="_blank" does on a Link
    DATA temp6 TYPE string_table.
    DATA temp7 LIKE LINE OF temp6.
    CLEAR temp6.
    INSERT `REDIRECT` INTO TABLE temp6.
    temp7 = |\{ URL: '{ href }', NEW_WINDOW: true \}|.
    INSERT temp7 INTO TABLE temp6.
    result = client->follow_up_action(
                 val   = client->cs_event-urlhelper
                 t_arg = temp6 ).

  ENDMETHOD.


  METHOD render_package.

    " collapsible: fourteen packages are a long page, and most readers came for
    " one of them
    DATA panel TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA temp8 LIKE sy-subrc.
    DATA table TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA temp9 TYPE string_table.
    panel = page->ele( `Panel`
        )->a( n = `headerText` t = title
        )->a( n = `expandable` v = `true`
        )->a( n = `expanded`   v = `true`
        )->a( n = `width`      v = `auto`
        )->a( n = `class`      v = `sapUiSmallMarginBottom` ).

    panel->tag( `Text`
        )->a( n = `text`  t = hint
        )->a( n = `class` v = `sapUiSmallMarginBottom` ).

    " "not on this system" alone leaves the reader guessing what to install.
    " A row is missing for one of two reasons, and the strip names both: the
    " package never came in - each one has an abapGit branch of its own - or
    " it came in and the release cannot activate it
    READ TABLE samples WITH KEY installed = abap_false TRANSPORTING NO FIELDS.
    temp8 = sy-subrc.
    IF temp8 = 0.
      panel->tag( `MessageStrip`
          )->a( n = `text`     t = |Not on this system? Pull the abapGit branch { branch } of { cs_url-stack } | &&
                                   |- it carries this package alone, main carries all of them. Installed and | &&
                                   |still listed here: this release cannot activate it - src/{ substring( val = branch len = 2 ) }/README.md | &&
                                   |says what it needs.|
          )->a( n = `type`     v = `Warning`
          )->a( n = `showIcon` v = `true`
          )->a( n = `class`    v = `sapUiSmallMarginBottom` ).
    ENDIF.

    table = panel->ele( `Table`
        )->a( n = `items` v = items ).

    table->ele( `columns`
        )->ele( `Column`
            )->a( n = `width` v = `4rem`
            )->tag( `Text`
                )->a( n = `text` v = `#`
        )->end(
        )->ele( `Column`
            )->tag( `Text`
                )->a( n = `text` v = `Sample`
        )->end(
        )->ele( `Column`
            )->a( n = `demandPopin`    v = `true`
            )->a( n = `minScreenWidth` v = `Tablet`
            )->tag( `Text`
                )->a( n = `text` v = `Shows`
        )->end(
        )->ele( `Column`
            )->a( n = `demandPopin`    v = `true`
            )->a( n = `minScreenWidth` v = `Desktop`
            )->tag( `Text`
                )->a( n = `text` v = `Class`
        )->end(
        )->ele( `Column`
            )->a( n = `width` v = `9rem`
            )->tag( `Text`
                )->a( n = `text` v = `Status`
        )->end(
        )->ele( `Column`
            )->a( n = `width`  v = `7rem`
            )->a( n = `hAlign` v = `End`
            )->tag( `Text`
                )->a( n = `text` v = `Demo` ).

    CLEAR temp9.
    INSERT `${URL}` INTO TABLE temp9.
    table->ele( `items`
        )->ele( `ColumnListItem`
            )->ele( `cells`
                )->tag( `Text`
                    )->a( n = `text` v = `{NO}`
                )->tag( `Text`
                    )->a( n = `text` v = `{TITLE}`
                )->tag( `Text`
                    )->a( n = `text` v = `{DETAIL}`
                )->tag( `Text`
                    )->a( n = `text` v = `{CLASSNAME}`
                )->tag( `ObjectStatus`
                    )->a( n = `text`  v = `{STATUS}`
                    )->a( n = `state` v = `{STATE}`
                )->tag( `Button`
                    )->a( n = `text` v = `Open`
                    )->a( n = `icon` v = `sap-icon://play`
                    " a sample that is not on this system has no URL worth
                    " opening - the row stays, the button does not work
                    )->a( n = `enabled` v = `{INSTALLED}`
                    " ${URL} is resolved by UI5 against the row the button
                    " sits in, so one wire serves every sample - and
                    " follow_up_action keeps it a frontend action, which is what
                    " lets the browser accept the new tab
                    )->a( n = `press` v = client->follow_up_action(
                                              val   = client->cs_event-open_new_tab
                                              t_arg = temp9 ) ).

  ENDMETHOD.


  METHOD sample.

    " the address the browser has to open for that class - same ICF node and
    " same url parameters as the running overview, only app_start exchanged
    DATA s_config TYPE /z2ui5/if_client=>ty_s_get-s_config.
    DATA name TYPE string.
    DATA temp11 TYPE /z2ui5/cl_smps_app_000=>ty_s_sample-state.
    DATA temp12 TYPE /z2ui5/cl_smps_app_000=>ty_s_sample-status.
    s_config = client->get( )-s_config.
    " the catalogue names the class without the installation's prefix
    name = to_upper( |{ own_prefix( ) }{ classname }| ).

    CLEAR result.
    result-no = no.
    result-title = title.
    result-detail = detail.
    result-classname = name.
    result-installed = class_check_installed( name ).
    result-url = app_get_url( classname = name
origin = s_config-origin
pathname = s_config-pathname
search = s_config-search
hash = s_config-hash ).

    " an enum typed property rejects the empty string, so the rows that are
    " fine say None rather than nothing
    IF result-installed = abap_true.
      temp11 = `None`.
    ELSE.
      temp11 = `Warning`.
    ENDIF.
    result-state  = temp11.
    IF result-installed = abap_true.
      temp12 = ``.
    ELSE.
      temp12 = `not on this system`.
    ENDIF.
    result-status = temp12.

  ENDMETHOD.


  METHOD class_check_installed.

    DATA obj TYPE REF TO object ##NEEDED.

    " a dynamic class name has to be in upper case, and own_prefix( ) is
    " lower case - the demo data classes arrive here as z2ui5_CL_SMPS_DATA_TRV
    DATA name TYPE string.
    name = to_upper( val ).

    TRY.
        CREATE OBJECT obj TYPE (name).
        result = abap_true.
      CATCH cx_root ##CATCH_ALL.
        " absent, inactive, or not activatable on this release - for a sample
        " row these are the same answer: it cannot be started
        result = abap_false.
    ENDTRY.

  ENDMETHOD.


  METHOD class_check_exists.

    " Existence, and nothing else - the same question the framework's start
    " page asks (z2ui5_cl_ui5_util_context=>rtti_check_class_exists). The
    " header used class_check_installed( ) for this, which loads the whole
    " class pool of the OTHER repository's overview app together with
    " everything it statically references, and runs its constructor. Every
    " failure in there - a helper class of that repository the release cannot
    " activate, a repository that landed on the system only in part - came back
    " as "not installed on this system", so the icon offered the abapGit link
    " for a repository that is sitting right there and refused to navigate.
    " Whether the app then starts is the navigation's question, and since the
    " silent catch there is gone it says why when it cannot.
    TRY.
        cl_abap_classdescr=>describe_by_name( EXPORTING  p_name         = val
                                              EXCEPTIONS type_not_found = 1 ).
        IF sy-subrc = 0.
          result = abap_true.
        ENDIF.

      CATCH cx_root ##CATCH_ALL.
        result = abap_false.
    ENDTRY.

  ENDMETHOD.


  METHOD own_prefix.

    " z2ui5_ - or, in an installation renamed into another namespace, the
    " customer name or namespace that took its place: the part of this
    " class's own name in front of CL_SMPS_APP_000
    DATA name TYPE string.
    name = substring_after( val = cl_abap_classdescr=>get_class_name( me ) sub = `=` ).
    result = to_lower( substring_before( val = name sub = `CL_SMPS_APP_000` ) ).

  ENDMETHOD.


  METHOD data_reset.

    " upper case, for the reason class_check_installed( ) gives
    DATA name TYPE string.
        DATA error TYPE REF TO cx_root.
    name = to_upper( classname ).

    " two different answers: a class that is not there means the package is
    " not installed, and that is no error. Anything else went wrong INSIDE the
    " reset and has to reach the reader - swallowed, a failed reset would
    " read as "not installed"
    TRY.
        CALL METHOD (name)=>('DATA_RESET')
          RECEIVING
            result = result.
      CATCH cx_sy_dyn_call_illegal_class.
        CLEAR result.
      CATCH cx_root INTO error.
        result = |the reset failed - { error->get_text( ) }|.
    ENDTRY.

  ENDMETHOD.


  METHOD model_init.

    DATA temp1 TYPE xsdboolean.
    temp1 = boolc( class_check_installed( own_prefix( ) && cs_class-data_trv ) = abap_true
OR class_check_installed( own_prefix( ) && cs_class-data_trd ) = abap_true
OR class_check_installed( own_prefix( ) && cs_class-data_req ) = abap_true ).
    demo_data_installed = temp1.

    INSERT sample( no        = `315`
                   title     = `Two OData models in one view`
                   detail    = `one table bound to each, the first with its column headers from the metadata`
                   classname = `CL_SMPS_APP_315` ) INTO TABLE t_odata.

    INSERT sample( no        = `313`
                   title     = `SmartFilterBar and SmartTable`
                   detail    = `with variant management - UI_PRODUCTLIST`
                   classname = `CL_SMPS_APP_313` ) INTO TABLE t_smart.
    INSERT sample( no        = `314`
                   title     = `Switch the default model`
                   detail    = `device, HTTP and OData model side by side - GWSAMPLE_BASIC`
                   classname = `CL_SMPS_APP_314` ) INTO TABLE t_smart.
    INSERT sample( no        = `319`
                   title     = `SmartMultiInput to SELECT-OPTIONS`
                   detail    = `UI conditions mapped 1:1 onto an ABAP range table`
                   classname = `CL_SMPS_APP_319` ) INTO TABLE t_smart.
    INSERT sample( no        = `475`
                   title     = `SmartField inside a SmartForm`
                   detail    = `the price of one product read from the service - its label and its type come from the metadata - GWSAMPLE_BASIC`
                   classname = `CL_SMPS_APP_475` ) INTO TABLE t_smart.
    INSERT sample( no        = `476`
                   title     = `SmartForm, display/edit toggle`
                   detail    = `a form of product and supplier fields with a switch between display and edit - what is typed is not saved - GWSAMPLE_BASIC`
                   classname = `CL_SMPS_APP_476` ) INTO TABLE t_smart.
    INSERT sample( no        = `477`
                   title     = `SmartFilterBar driving a SmartTable`
                   detail    = `the filter bar builds its fields and the table its columns from the metadata, and one drives the other - GWSAMPLE_BASIC`
                   classname = `CL_SMPS_APP_477` ) INTO TABLE t_smart.
    INSERT sample( no        = `478`
                   title     = `Page variant management`
                   detail    = `one variant that saves the filter bar and the table together - GWSAMPLE_BASIC`
                   classname = `CL_SMPS_APP_478` ) INTO TABLE t_smart.
    INSERT sample( no        = `479`
                   title     = `SmartChart with NavigationPopover`
                   detail    = `an analytical service - you supply the path`
                   classname = `CL_SMPS_APP_479` ) INTO TABLE t_smart.
    INSERT sample( no        = `493`
                   title     = `Classic FilterBar with variant management`
                   detail    = `no service needed - the data is ABAP`
                   classname = `CL_SMPS_APP_493` ) INTO TABLE t_smart.

    INSERT sample( no        = `001`
                   title     = `Read a travel`
                   detail    = `reads one instance by its key - a missing key comes back in FAILED, not as an exception`
                   classname = `CL_SMPS_APP_001` ) INTO TABLE t_rap.
    INSERT sample( no        = `002`
                   title     = `Create a travel`
                   detail    = `MODIFY ... CREATE, key from MAPPED`
                   classname = `CL_SMPS_APP_002` ) INTO TABLE t_rap.
    INSERT sample( no        = `003`
                   title     = `Update a travel`
                   detail    = `changes single fields of one instance - UPDATE FIELDS names what may be touched`
                   classname = `CL_SMPS_APP_003` ) INTO TABLE t_rap.
    INSERT sample( no        = `004`
                   title     = `Delete a travel`
                   detail    = `deletes one instance - MODIFY ... DELETE FROM`
                   classname = `CL_SMPS_APP_004` ) INTO TABLE t_rap.
    INSERT sample( no        = `005`
                   title     = `Manage travels - the complete app`
                   detail    = `01-04 plus EXECUTE and COMMIT ENTITIES RESPONSE OF`
                   classname = `CL_SMPS_APP_005` ) INTO TABLE t_rap.
    INSERT sample( no        = `029`
                   title     = `Mass change with preview`
                   detail    = `Several travels changed in one go - the new values are previewed next to the old ones, one MODIFY ENTITIES ... UPDATE saves them, and a refusal is shown on its row`
                   classname = `CL_SMPS_APP_029` ) INTO TABLE t_rap.
    INSERT sample( no        = `030`
                   title     = `Approval worklist`
                   detail    = `An approval worklist - the open travels, several selected and accepted or rejected with one EXECUTE, the list shrinking as they are decided`
                   classname = `CL_SMPS_APP_030` ) INTO TABLE t_rap.
    INSERT sample( no        = `032`
                   title     = `Edit with conflict check`
                   detail    = `Edit a travel without a stateful session - the app remembers LastChangedAt when it reads, and Save refuses the change if someone else saved the travel in between`
                   classname = `CL_SMPS_APP_032` ) INTO TABLE t_rap.

    INSERT sample( no        = `006`
                   title     = `Which travels have a draft?`
                   detail    = `READ ... %is_draft = mk-on`
                   classname = `CL_SMPS_APP_006` ) INTO TABLE t_draft.
    INSERT sample( no        = `007`
                   title     = `Enter draft mode`
                   detail    = `Edit copies the active instance into a new draft, Resume picks up an existing one`
                   classname = `CL_SMPS_APP_007` ) INTO TABLE t_draft.
    INSERT sample( no        = `008`
                   title     = `Change and save a draft`
                   detail    = `UPDATE ... %is_draft = mk-on`
                   classname = `CL_SMPS_APP_008` ) INTO TABLE t_draft.
    INSERT sample( no        = `009`
                   title     = `Leave draft mode`
                   detail    = `EXECUTE Activate / Discard`
                   classname = `CL_SMPS_APP_009` ) INTO TABLE t_draft.
    INSERT sample( no        = `010`
                   title     = `Manage travels with draft - the complete app`
                   detail    = `a whole app, not a snippet - the complete draft lifecycle in one screen`
                   classname = `CL_SMPS_APP_010` ) INTO TABLE t_draft.

    INSERT sample( no        = `011`
                   title     = `Create tickets through the BO`
                   detail    = `every create and update raises an entity event`
                   classname = `CL_SMPS_APP_011` ) INTO TABLE t_events.
    INSERT sample( no        = `012`
                   title     = `The event log`
                   detail    = `what the handler wrote, newest first`
                   classname = `CL_SMPS_APP_012` ) INTO TABLE t_events.

    INSERT sample( no        = `486`
                   title     = `The basics - a counter in a static container`
                   detail    = `counts up while the session is stateful, starts over once it is not`
                   classname = `CL_SMPS_APP_486` ) INTO TABLE t_stateful.
    INSERT sample( no        = `485`
                   title     = `Set and read an ENQUEUE lock`
                   detail    = `ENQUEUE_E_TABLE and ENQUEUE_READ, end and restart the session`
                   classname = `CL_SMPS_APP_485` ) INTO TABLE t_stateful.
    INSERT sample( no        = `490`
                   title     = `One lock per screen`
                   detail    = `every Next Lock View takes the next VARKEY, going back releases it`
                   classname = `CL_SMPS_APP_490` ) INTO TABLE t_stateful.

    INSERT sample( no        = `489`
                   title     = `A news feed over WebSocket`
                   detail    = `connect, publish, count the active connections - no JavaScript`
                   classname = `CL_SMPS_APP_489` ) INTO TABLE t_websocket.

    INSERT sample( no        = `487`
                   title     = `Play a sound from the MIME repository`
                   detail    = `a success and an error tone, addressed by their ICF path`
                   classname = `CL_SMPS_APP_487` ) INTO TABLE t_mime.

    INSERT sample( no        = `481`
                   title     = `Read the startup parameters`
                   detail    = `what the tile passed in - client->get( )-t_comp_params`
                   classname = `CL_SMPS_APP_481` ) INTO TABLE t_launchpad.
    INSERT sample( no        = `482`
                   title     = `Set the shell title`
                   detail    = `follow_up_action( cs_event-set_title_launchpad )`
                   classname = `CL_SMPS_APP_482` ) INTO TABLE t_launchpad.
    INSERT sample( no        = `483`
                   title     = `Cross-app navigation - sender`
                   detail    = `hands two values over to another tile`
                   classname = `CL_SMPS_APP_483` ) INTO TABLE t_launchpad.
    INSERT sample( no        = `484`
                   title     = `Cross-app navigation - receiver`
                   detail    = `reads them back out of its startup parameters`
                   classname = `CL_SMPS_APP_484` ) INTO TABLE t_launchpad.
    INSERT sample( no        = `025`
                   title     = `Build the URL of a launchpad app`
                   detail    = `Builds the URL of a launchpad app from semantic object, action and parameters - through cl_lsapi_manager where the system has it, as an intent URL of its own where it does not`
                   classname = `CL_SMPS_APP_025` ) INTO TABLE t_launchpad.
    INSERT sample( no        = `026`
                   title     = `Smart link popover with getLinks`
                   detail    = `a list of products whose ids are smart links - a press asks the launchpad which apps the user may open for the product and lists them in a popover`
                   classname = `CL_SMPS_APP_026` ) INTO TABLE t_launchpad.
    INSERT sample( no        = `027`
                   title     = `Full width`
                   detail    = `follow_up_action( cs_event-set_app_full_width ) - the app takes the launchpad's whole width instead of the shell's letterbox`
                   classname = `CL_SMPS_APP_027` ) INTO TABLE t_launchpad.

    INSERT sample( no        = `013`
                   title     = `Settings and connection test`
                   detail    = `where the two AI samples get their model from - provider, destination, model and key, saved once and tested with one press`
                   classname = `CL_SMPS_APP_013` ) INTO TABLE t_ai.
    INSERT sample( no        = `014`
                   title     = `Chat with a language model`
                   detail    = `a chat with a real language model over HTTPS - the conversation goes out, the answer comes back, the provider is configuration`
                   classname = `CL_SMPS_APP_014` ) INTO TABLE t_ai.
    INSERT sample( no        = `015`
                   title     = `Summarize a table with AI`
                   detail    = `a table of sales figures and one button - the rows go to a language model as context, its summary comes back into a panel`
                   classname = `CL_SMPS_APP_015` ) INTO TABLE t_ai.

    INSERT sample( no        = `016`
                   title     = `Upload a file through a RAP action`
                   detail    = `EXECUTE uploadFile with a deep parameter - the file travels as a stream property, download and delete included`
                   classname = `CL_SMPS_APP_016` ) INTO TABLE t_upload.

    INSERT sample( no        = `017`
                   title     = `Feature control with GET PERMISSIONS`
                   detail    = `GET PERMISSIONS asks the business object what may happen to each request - the buttons follow its answer, and the business object refuses the rest anyway`
                   classname = `CL_SMPS_APP_017` ) INTO TABLE t_actions.
    INSERT sample( no        = `018`
                   title     = `Parameters, factory actions, defaults`
                   detail    = `Actions with a parameter - a default function proposes a new request, a static factory action creates it, a factory action copies one, and reject asks for its reason in a popup`
                   classname = `CL_SMPS_APP_018` ) INTO TABLE t_actions.
    INSERT sample( no        = `019`
                   title     = `Validate on change with a determine action`
                   detail    = `A determine action runs the validation of the business object before the save - the quantity is checked on every change, and nothing is saved until Save`
                   classname = `CL_SMPS_APP_019` ) INTO TABLE t_actions.
    INSERT sample( no        = `020`
                   title     = `One business object, two contracts`
                   detail    = `One business object, two contracts - approve through the projection Z2UI5_C_SMPS_REQ or on the business object itself, and the handler records which one it was`
                   classname = `CL_SMPS_APP_020` ) INTO TABLE t_actions.

    INSERT sample( no        = `021`
                   title     = `Read an uploaded XLSX file`
                   detail    = `An .xlsx file from the FileUploader read with the XCO XLSX library - the first worksheet becomes an ABAP table and is shown as it arrived`
                   classname = `CL_SMPS_APP_021` ) INTO TABLE t_office.
    INSERT sample( no        = `022`
                   title     = `Export a table as XLSX file`
                   detail    = `The table on the screen written into an .xlsx file with the XCO XLSX library and handed to the browser as a download - a header row, then one row per line`
                   classname = `CL_SMPS_APP_022` ) INTO TABLE t_office.
    INSERT sample( no        = `023`
                   title     = `Send a table as XLSX attachment`
                   detail    = `A mail with an .xlsx attachment, sent with cl_bcs_mail_message - recipient, subject and text from the screen, the attachment written with the XCO XLSX library`
                   classname = `CL_SMPS_APP_023` ) INTO TABLE t_office.
    INSERT sample( no        = `028`
                   title     = `Import an XLSX file into a RAP business object`
                   detail    = `An .xlsx file of travels checked row by row and created in the RAP business object with one MODIFY ENTITIES - every refusal lands on the row it belongs to`
                   classname = `CL_SMPS_APP_028` ) INTO TABLE t_office.
    INSERT sample( no        = `031`
                   title     = `Report with selection and export`
                   detail    = `A report as it is written every day - a selection with ranges, the result in a table with a total, and the same rows exported as .xlsx with XCO`
                   classname = `CL_SMPS_APP_031` ) INTO TABLE t_office.

    INSERT sample( no        = `024`
                   title     = `Render Adobe Forms to PDF, one file or a ZIP`
                   detail    = `Renders Adobe Forms of the system to PDF with FP_JOB_OPEN and the generated function module - one form as a PDF download, several at once as one ZIP file`
                   classname = `CL_SMPS_APP_024` ) INTO TABLE t_forms.

  ENDMETHOD.


  METHOD app_get_url.

    DATA lt_param TYPE /z2ui5/cl_smps_app_000=>ty_t_param.
    DATA temp13 TYPE /z2ui5/cl_smps_app_000=>ty_s_param.
    DATA temp14 TYPE string.
    DATA lv_hash LIKE temp14.
      DATA lv_content LIKE lv_hash.
        DATA lv_off TYPE i.
    lt_param = url_param_get_tab( search ).
    DELETE lt_param WHERE n = `app_start`.
    CLEAR temp13.
    temp13-n = `app_start`.
    temp13-v = to_lower( classname ).
    INSERT temp13 INTO TABLE lt_param.

    " keep only the launchpad shell part of the hash: the app-owned part
    " (leading `/` standalone, or everything after `&/` inside the FLP)
    " carries THIS app's route/app-state, which the backend prefers over
    " app_start - appending it verbatim would re-open the overview instead of
    " the sample that was asked for
    temp14 = hash.
    lv_hash = temp14.
    IF lv_hash IS NOT INITIAL.
      lv_content = lv_hash.
      IF lv_content(1) = `#`.
        lv_content = substring( val = lv_content off = 1 ).
      ENDIF.
      IF lv_content IS INITIAL OR lv_content(1) = `/`.
        " pure app hash (route or app-state) - drop it entirely
        lv_hash = ``.
      ELSE.
        " inside the FLP keep the shell part, cut the app part after `&/`
        lv_off = find( val = lv_content sub = `&/` ).
        IF lv_off = 0.
          lv_hash = ``.
        ELSEIF lv_off > 0.
          lv_hash = |#{ lv_content(lv_off) }|.
        ELSE.
          lv_hash = |#{ lv_content }|.
        ENDIF.
      ENDIF.
    ENDIF.

    result = |{ origin }{ pathname }?| && url_param_create_url( lt_param ) && lv_hash.

  ENDMETHOD.


  METHOD url_param_get_tab.

    " a full URL or a request URI carries a path before its query: cut at
    " the FIRST `?` only. A later `?` is a legal, unencoded character of a
    " value (`title=why?`) - cutting there dropped every parameter before it
    " declared, not inline: DATA( ) from a generic CLIKE parameter is "fixed
    " type STRING used for generic type CLIKE" in the extended check
    DATA lv_search TYPE string.
    DATA lv_startup TYPE string.
      DATA lv_before TYPE string.
      DATA lv_packed TYPE string.
      DATA lv_rest TYPE string.
    TYPES temp1 TYPE STANDARD TABLE OF string WITH DEFAULT KEY.
DATA lt_param TYPE temp1.
    DATA temp15 LIKE LINE OF lt_param.
    DATA lr_param LIKE REF TO temp15.
      DATA lv_name TYPE string.
      DATA lv_value TYPE string.
      DATA temp16 TYPE /z2ui5/cl_smps_app_000=>ty_s_param.
    lv_search = val.
    IF lv_search CS `?`.
      lv_search = substring_after( val = lv_search sub = `?` ).
    ENDIF.

    " The FLP packs the target's own parameters into ONE value,
    " sap-startup-params, with its `=` and `&` percent-encoded. Prepend &
    " before searching so it is also unwrapped when it is the first/only
    " query parameter (typical FLP target mapping). Only THAT value is
    " decoded: decoding the whole query first tore every legitimately encoded
    " `&` or `=` in any other value apart (`a=x%26y` became a=x and y=), and
    " what stands BEFORE the wrapper - sap-client, sap-language - is kept:
    " it used to be dropped from every link built from this table
    " (abap2UI5's z2ui5_cl_ui5_util_context carries the same fix)
    lv_startup = substring_after( val = |&{ lv_search }| sub = `&sap-startup-params=` ).
    IF lv_startup IS NOT INITIAL.
      " lv_before keeps the prepended `&`, so the empty first segment it
      " produces below is skipped like a trailing one
      lv_before = substring_before( val = |&{ lv_search }| sub = `&sap-startup-params=` ).
      SPLIT lv_startup AT `&` INTO lv_packed lv_rest.
      lv_packed = replace( val  = lv_packed
                           sub  = `%3D`
                           with = `=`
                           occ  = 0 ).
      " RFC 3986 allows lowercase hex digits in percent-encodings, so decode
      " %3d the same way as %3D (%26 contains no letters and needs no twin)
      lv_packed = replace( val  = lv_packed
                           sub  = `%3d`
                           with = `=`
                           occ  = 0 ).
      lv_packed = replace( val  = lv_packed
                           sub  = `%26`
                           with = `&`
                           occ  = 0 ).
      " the encoding of the wrapper itself, and last: a blank inside it came
      " as `%2520` and is `%20` in a plain query, and a `%253D` is the value's
      " own `%3D`, never a separator
      lv_packed = replace( val  = lv_packed
                           sub  = `%25`
                           with = `%`
                           occ  = 0 ).
      lv_search = lv_packed.
      IF lv_rest IS NOT INITIAL.
        lv_search = |{ lv_packed }&{ lv_rest }|.
      ENDIF.
      IF lv_before IS NOT INITIAL.
        lv_search = |{ lv_before }&{ lv_search }|.
      ENDIF.
    ENDIF.

    SPLIT lv_search AT `&` INTO TABLE lt_param.

    LOOP AT lt_param REFERENCE INTO lr_param.
      SPLIT lr_param->* AT `=` INTO lv_name lv_value.
      " an empty segment (empty search string, trailing &) would otherwise
      " produce a phantom nameless parameter that url_param_create_url
      " writes back out as a stray `=&`
      IF lv_name IS INITIAL.
        CONTINUE.
      ENDIF.
      " normalize the name so the app_start lookup is case-insensitive on
      " every input shape - the value keeps its original case
      CLEAR temp16.
      temp16-n = to_lower( condense( lv_name ) ).
      temp16-v = lv_value.
      INSERT temp16 INTO TABLE rt_params.
    ENDLOOP.

  ENDMETHOD.


  METHOD url_param_create_url.

    DATA ls_param LIKE LINE OF t_params.
    LOOP AT t_params INTO ls_param.
      result = |{ result }{ ls_param-n }={ ls_param-v }&|.
    ENDLOOP.
    result = shift_right( val = result sub = `&` ).

  ENDMETHOD.

ENDCLASS.
