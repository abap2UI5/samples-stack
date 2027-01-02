" @keywords stateful session lock enqueue dequeue set_session_stateful
" @summary ENQUEUE_E_TABLE and ENQUEUE_READ, end and restart the session
CLASS /z2ui5/cl_smps_app_485 DEFINITION PUBLIC.

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_app.

    DATA session_text TYPE string READ-ONLY.
    DATA lock_text TYPE string READ-ONLY.
    DATA:
      BEGIN OF error READ-ONLY,
        text TYPE string,
        flag TYPE abap_bool,
      END OF error.

  PROTECTED SECTION.
    DATA lock_counter TYPE i.
    DATA session_is_stateful TYPE abap_bool.

    METHODS initialize_view
      IMPORTING
        client TYPE REF TO /z2ui5/if_client.

    METHODS on_event
      IMPORTING
        client TYPE REF TO /z2ui5/if_client.

    METHODS set_session_stateful
      IMPORTING
        client   TYPE REF TO /z2ui5/if_client
        stateful TYPE abap_bool.

    METHODS update_lock_counter.

  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_smps_app_485 IMPLEMENTATION.

  METHOD /z2ui5/if_app~main.
        DATA temp3 LIKE error.
              DATA x_error TYPE REF TO lcx_error.
        DATA lx TYPE REF TO cx_root.

    " not the canonical chain, on purpose: init and the return from another
    " app each set the stateful session before they build the view, and the
    " error of the last roundtrip is cleared on every one
    TRY.

        CLEAR temp3.
        error = temp3.

        IF client->check_on_init( ) IS NOT INITIAL.
          " the view first: the counter reads the lock table through a
          " function module that can fail, and the bound text reaches the
          " browser either way - after the view, a failure leaves a screen
          " under the error box instead of none
          set_session_stateful( client = client stateful = abap_true ).
          initialize_view( client ).
          update_lock_counter( ).
        ELSEIF client->check_on_navigated( ) IS NOT INITIAL.
          " the session as the user left it - switching it back on here
          " would undo an "End session" on every navigation
          set_session_stateful( client = client stateful = session_is_stateful ).
          initialize_view( client ).
          " read anew: an app restored from its draft starts in a session of
          " its own, and the text it was saved with is about the old one
          update_lock_counter( ).
        ELSEIF client->check_on_event( ) IS NOT INITIAL.
          TRY.
              on_event( client ).
            " a lock that could not be taken is the outcome this sample is
            " about, so it is shown in the MessageStrip of the view rather
            " than in a popup - see lcx_error in the local implementations
            CATCH lcx_error INTO x_error.
              error-text = x_error->get_text( ).
              error-flag = abap_true.
          ENDTRY.
        ENDIF.

      CATCH cx_root INTO lx.
        client->message_box_display( lx->get_text( ) ).
    ENDTRY.

  ENDMETHOD.


  METHOD on_event.
        DATA temp4 TYPE string.
        DATA locks_before TYPE i.
        DATA temp5 TYPE string.

    CASE client->get_event( ).
      WHEN `BACK`.
        set_session_stateful( client = client stateful = abap_false ).
        client->nav_app_leave( ).
      WHEN `LOCK`.
        lcl_locking=>acquire_lock( ).
        " without a stateful session the lock does not reach the next click:
        " the session that holds it ends with this roundtrip
        IF session_is_stateful = abap_true.
          temp4 = `Lock acquired. Press 'Refresh lock status'`.
        ELSE.
          temp4 = `Lock acquired, but it ends with this roundtrip - start the session again first`.
        ENDIF.
        client->message_toast_display( temp4 ).
      WHEN `END_SESSION`.
        set_session_stateful( client = client stateful = abap_false ).
      WHEN `START_SESSION`.
        set_session_stateful( client = client stateful = abap_true ).
      WHEN `REFRESH`.
        update_lock_counter( ).
      WHEN `ROLLBACK`.
        " read before and after, so the toast says what the ROLLBACK
        " released and not what the last Refresh happened to show
        locks_before = lcl_locking=>get_lock_counter( ).
        ROLLBACK WORK.
        update_lock_counter( ).
        IF locks_before > 0 AND lock_counter = 0.
          temp5 = `ROLLBACK WORK done, the lock is released`.
        ELSEIF lock_counter > 0.
          temp5 = `ROLLBACK WORK done, the lock is still held`.
        ELSE.
          temp5 = `ROLLBACK WORK done, there was no lock to release`.
        ENDIF.
        client->message_toast_display( temp5 ).
    ENDCASE.

  ENDMETHOD.


  METHOD initialize_view.

    DATA view TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA page TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA vbox TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA hbox TYPE REF TO /z2ui5/cl_ui5_view_builder.
    view = /z2ui5/cl_ui5_view_builder=>factory(
        )->ele( n = `View` ns = `mvc`
            )->a( n = `displayBlock` v = `true`
            )->a( n = `height`       v = `100%`
            )->a( n = `xmlns`        v = `sap.m`
            )->a( n = `xmlns:mvc`    v = `sap.ui.core.mvc`
            )->a( n = `xmlns:tnt`    v = `sap.tnt` ).

    page = view->ele( `Shell`
        )->ele( `Page`
            )->a( n = `title`          v = `abap2UI5 - Sample: Sticky Session with Locks (ABAP Standard Only)`
            )->a( n = `showNavButton`  b = client->check_app_prev_stack( )
            )->a( n = `navButtonPress` v = client->_event( `BACK` ) ).

    page->tag( `MessageStrip`
        )->a( n = `text`    v = client->_bind( error-text )
        )->a( n = `type`    v = `Error`
        )->a( n = `visible` v = client->_bind( error-flag ) ).

    page->tag( `MessageStrip`
        )->a( n = `text`     v = `Press Lock, then Refresh lock status - SM12 holds the lock now. End session and refresh ` &&
                                 `again: the lock went away with the session that held it, so start the session again ` &&
                                 `before the next Lock. Rollback Work releases it while the session goes on.`
        )->a( n = `type`     v = `Information`
        )->a( n = `showIcon` v = `true`
        )->a( n = `class`    v = `sapUiSmallMarginBottom` ).

    vbox = page->ele( `VBox` ).

    hbox = vbox->ele( `HBox`
        )->a( n = `alignItems` v = `Center` ).

    hbox->ele( n = `InfoLabel` ns = `tnt`
        )->a( n = `text` v = client->_bind( session_text ) ).

    hbox->tag( `Button`
        )->a( n = `press` v = client->_event( `END_SESSION` )
        )->a( n = `text`  v = `End session` ).

    hbox->tag( `Button`
        )->a( n = `press` v = client->_event( `START_SESSION` )
        )->a( n = `text`  v = `Start session again` ).

    hbox = vbox->ele( `HBox`
        )->a( n = `alignItems` v = `Center` ).
    hbox->tag( `Label`
        )->a( n = `text`  v = `press button to create lock entry (SM12) in backend session`
        )->a( n = `class` v = `sapUiTinyMarginEnd` ).
    hbox->tag( `Button`
        )->a( n = `press` v = client->_event( `LOCK` )
        )->a( n = `text`  v = `Lock`
        )->a( n = `type`  v = `Emphasized` ).

    hbox = vbox->ele( `HBox` ).

    hbox->tag( `Button`
        )->a( n = `press` v = client->_event( `REFRESH` )
        )->a( n = `text`  v = `Refresh lock status` ).

    hbox->tag( `Button`
        )->a( n = `press` v = client->_event( `ROLLBACK` )
        )->a( n = `text`  v = `Rollback Work` ).

    vbox->ele( `HBox`
        )->ele( n = `InfoLabel` ns = `tnt`
            )->a( n = `text` v = client->_bind( lock_text ) ).

    client->view_display( view->stringify( ) ).

  ENDMETHOD.


  METHOD set_session_stateful.

    client->set_session_stateful( stateful ).
    session_is_stateful = stateful.

    IF stateful = abap_true.
      session_text = `Session ON (stateful)`.

    ELSE.
      session_text = `Session OFF (stateless)`.
    ENDIF.

  ENDMETHOD.


  METHOD update_lock_counter.
    DATA temp6 TYPE string.

    " the counter belongs to the ONE lock entry of this sample: every Lock
    " the session presses again on the key it already holds counts it up,
    " SM12 still shows a single entry
    lock_counter = lcl_locking=>get_lock_counter( ).
    IF lock_counter = 0.
      temp6 = |No lock on { lcl_locking=>lock_key } in SM12|.
    ELSE.
      temp6 = |SM12 holds the lock on { lcl_locking=>lock_key } - requested { lock_counter } time(s)|.
    ENDIF.
    lock_text = temp6.

  ENDMETHOD.

ENDCLASS.
