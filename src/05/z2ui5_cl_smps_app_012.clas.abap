" @keywords rap business events log consumer subscribe
" @summary what the handler wrote, newest first
"! <p class="shorttext synchronized">Business Events - Event Log App</p>
"! The consumer half of the package, as far as a UI sees it: this app only
"! reads the log table, the newest 100 entries first. The rows are written by
"! z2ui5_cl_smps_evt_tck, a class declared FOR EVENTS OF z2ui5_r_smps_tck -
"! the runtime calls its local handler (cl_abap_behavior_event_handler) for
"! every event the business object raised, asynchronously and after the
"! COMMIT of whoever changed the ticket. Neither z2ui5_cl_smps_app_011 nor
"! this app knows the handler: press Refresh a moment after a change there.
"!
"! What it needs: a release that carries RAP business events and their local
"! handler - the README of this package says which.
CLASS z2ui5_cl_smps_app_012 DEFINITION PUBLIC CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES z2ui5_if_app.

    TYPES:
      BEGIN OF ty_s_log,
        event_name TYPE z2ui5_e_smps_evt_name,
        log_text   TYPE z2ui5_e_smps_log_text,
        created_by TYPE syuname,
      END OF ty_s_log.
    DATA mt_log TYPE STANDARD TABLE OF ty_s_log WITH EMPTY KEY.

  PROTECTED SECTION.
    DATA client TYPE REF TO z2ui5_if_client.

    METHODS data_read.
    METHODS view_display.

  PRIVATE SECTION.
ENDCLASS.


CLASS z2ui5_cl_smps_app_012 IMPLEMENTATION.

  METHOD z2ui5_if_app~main.
    me->client = client.
    IF client->check_on_init( ).
      data_read( ).
      view_display( ).
    ELSEIF client->check_on_navigated( ).
      view_display( ).
    ELSEIF client->check_on_event( `REFRESH` ).
      data_read( ).
    ENDIF.
  ENDMETHOD.

  METHOD view_display.
    DATA(view) = z2ui5_cl_ui5_view_builder=>factory(
        )->ele( n = `View` ns = `mvc`
            )->a( n = `displayBlock` v = `true`
            )->a( n = `height`       v = `100%`
            )->a( n = `xmlns`        v = `sap.m`
            )->a( n = `xmlns:mvc`    v = `sap.ui.core.mvc` ).
    DATA(page) = view->ele( `Shell`
        )->ele( `Page`
            )->a( n = `title`          v = `abap2UI5 - Business Events - Event Log`
            )->a( n = `showNavButton`  b = client->check_app_prev_stack( )
            )->a( n = `navButtonPress` v = client->_event_nav_app_leave( ) ).

    DATA(table) = page->ele( `Table`
        )->a( n = `items`      v = client->_bind( mt_log )
        )->a( n = `noDataText` v = `No events yet - create a ticket in the Tickets app, then press refresh here. The handler runs after the commit, so an entry can take a moment to arrive` ).
    table->ele( `headerToolbar`
        )->ele( `Toolbar`
            )->tag( `Title`
                )->a( n = `text` v = `Business Events`
            )->tag( `ToolbarSpacer`
            )->tag( `Button`
                )->a( n = `press`   v = client->_event( `REFRESH` )
                )->a( n = `icon`    v = `sap-icon://refresh`
                )->a( n = `tooltip` v = `Refresh` ).

    table->ele( `columns`
        )->ele( `Column`
            )->tag( `Text`
                )->a( n = `text` v = `Event`
        )->end(
        )->ele( `Column`
            )->tag( `Text`
                )->a( n = `text` v = `Details`
        )->end(
        )->ele( `Column`
            )->tag( `Text`
                )->a( n = `text` v = `User` ).

    table->ele( `items`
        )->ele( `ColumnListItem`
            )->ele( `cells`
                )->tag( `Text`
                    )->a( n = `text` v = `{EVENT_NAME}`
                )->tag( `Text`
                    )->a( n = `text` v = `{LOG_TEXT}`
                )->tag( `Text`
                    )->a( n = `text` v = `{CREATED_BY}` ).

    client->view_display( view->stringify( ) ).
  ENDMETHOD.

  METHOD data_read.
    SELECT FROM z2ui5_t_smps_log                        "#EC CI_NOWHERE
      FIELDS event_name, log_text, created_by
      ORDER BY created_at DESCENDING
      INTO CORRESPONDING FIELDS OF TABLE @mt_log
      UP TO 100 ROWS.
  ENDMETHOD.

ENDCLASS.
