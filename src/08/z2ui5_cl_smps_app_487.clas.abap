" @keywords mime audio sound play_audio mp3 follow_up_action
" @summary a success and an error tone, addressed by their ICF path
CLASS z2ui5_cl_smps_app_487 DEFINITION PUBLIC.

  PUBLIC SECTION.
    INTERFACES z2ui5_if_app.

    DATA magic_key TYPE string.
    DATA: BEGIN OF message,
            text TYPE string VALUE IS INITIAL,
            type TYPE string VALUE `None`,
          END OF message.

  PROTECTED SECTION.
    DATA client TYPE REF TO z2ui5_if_client.

    METHODS view_display.
    METHODS on_event.

  PRIVATE SECTION.
ENDCLASS.


CLASS z2ui5_cl_smps_app_487 IMPLEMENTATION.

  METHOD z2ui5_if_app~main.

    me->client = client.

    IF client->check_on_navigated( ) IS NOT INITIAL.
      view_display( ).
    ELSEIF client->check_on_event( ) IS NOT INITIAL.
      on_event( ).
    ENDIF.

  ENDMETHOD.


  METHOD view_display.

    DATA view TYPE REF TO z2ui5_cl_ui5_view_builder.
    DATA icfactive TYPE icfservloc-icfactive.
    DATA temp2 TYPE string.
    DATA vbox TYPE REF TO z2ui5_cl_ui5_view_builder.
    DATA temp1 TYPE string_table.
    view = z2ui5_cl_ui5_view_builder=>factory(
        )->ele( n = `View` ns = `mvc`
            )->a( n = `displayBlock` v = `true`
            )->a( n = `height`       v = `100%`
            )->a( n = `xmlns`        v = `sap.m`
            )->a( n = `xmlns:mvc`    v = `sap.ui.core.mvc` ).

    temp2 = `MIME_DEMO`.
SELECT
      SINGLE icfactive FROM icfservloc INTO icfactive
      
      WHERE icf_name = temp2.

    " Note, these are demo sounds and are part of the abap2UI5 sample repo.
    " They are NOT meant to use in production.
    vbox = view->ele( `Shell`
        )->ele( `Page`
            )->a( n = `title`          v = `abap2UI5 - Sample: Play Success and Error Sounds`
            )->a( n = `showNavButton`  b = client->check_app_prev_stack( )
            )->a( n = `navButtonPress` v = client->_event_nav_app_leave( )
            )->ele( `VBox`
                )->a( n = `class` v = `sapUiSmallMargin` ).

    IF icfactive = abap_false.
      vbox->tag( `MessageStrip`
          )->a( n = `text`    v = `ICF Service '/SAP/PUBLIC/BC/ABAP/mime_demo' is not active. Sounds will not play. Please activate the ICF service first.`
          )->a( n = `type`    v = `Warning`
          )->a( n = `visible` b = abap_true ).
    ENDIF.

    vbox->tag( `MessageStrip`
        )->a( n = `text`    v = client->_bind( message-text )
        )->a( n = `type`    v = client->_bind( message-type )
        )->a( n = `visible` v = `{= !!$` && client->_bind( message-text ) && ` }` ).
    vbox->tag( `Text`
        )->a( n = `text` v = `The magic key is: abap2UI5` ).
    vbox->tag( `Label`
        )->a( n = `text`     v = `Magic key`
        )->a( n = `labelFor` v = `inputApp` ).
    vbox->tag( `Input`
        )->a( n = `id`          v = `inputApp`
        )->a( n = `placeholder` v = `Enter magic key`
        )->a( n = `value`       v = client->_bind( magic_key )
        )->a( n = `submit`      v = client->_event( `enter` ) ).
    vbox->tag( `Button`
        )->a( n = `press` v = client->_event( `enter` )
        )->a( n = `text`  v = `Submit`
        )->a( n = `type`  v = `Accept` ).

    client->view_display( view->stringify( ) ).
    CLEAR temp1.
    INSERT `inputApp` INTO TABLE temp1.
    client->follow_up_action(
        val   = z2ui5_if_client=>cs_event-set_focus
        t_arg = temp1 ).

  ENDMETHOD.


  METHOD on_event.
        DATA temp3 TYPE string_table.
        DATA temp5 TYPE string_table.
      DATA temp7 TYPE string.

    IF client->get_event( ) = `enter`.

      IF magic_key = `abap2UI5`.
        CLEAR temp3.
        INSERT `/SAP/PUBLIC/BC/ABAP/mime_demo/z2ui5_smp_success.mp3` INTO TABLE temp3.
        client->follow_up_action(
            val   = z2ui5_if_client=>cs_event-play_audio
            t_arg = temp3 ).
        message-type = `Success`.
        message-text = `Hooray!`.

      ELSE.
        CLEAR temp5.
        INSERT `/SAP/PUBLIC/BC/ABAP/mime_demo/z2ui5_smp_error.mp3` INTO TABLE temp5.
        client->follow_up_action(
            val   = z2ui5_if_client=>cs_event-play_audio
            t_arg = temp5 ).
        message-type = `Error`.
        message-text = `That wasn't the magic key`.
      ENDIF.
      CLEAR temp7.
      magic_key = temp7.
    ENDIF.

  ENDMETHOD.

ENDCLASS.
