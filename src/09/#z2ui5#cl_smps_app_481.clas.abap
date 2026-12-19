" @keywords launchpad fiori flp startup parameters intent
" @summary what the tile passed in - client->get( )-t_comp_params
CLASS /z2ui5/cl_smps_app_481 DEFINITION PUBLIC.

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_app.

  PROTECTED SECTION.
    DATA client TYPE REF TO /z2ui5/if_client.

    METHODS view_display.

  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_smps_app_481 IMPLEMENTATION.

  METHOD /z2ui5/if_app~main.
      DATA text TYPE string.
      DATA t_params TYPE /z2ui5/if_client=>ty_t_name_value.
      DATA s_param LIKE LINE OF t_params.

    me->client = client.
    IF client->check_on_init( ) IS NOT INITIAL.

      IF client->get( )-check_launchpad_active = abap_false.
        client->message_box_display( `No Launchpad Active, Sample not working!` ).
      ENDIF.
      view_display( ).
    ELSEIF client->check_on_navigated( ) IS NOT INITIAL.
      view_display( ).
    ELSEIF client->check_on_event( `READ_PARAMS` ) IS NOT INITIAL.

      text = ``.
      " abap2ui5lint-disable-next-line start-param-by-hand -- lists every parameter the tile passed, so it reads the whole table; get_start_param( ) answers one name (z2ui5_cl_smps_app_484)
      t_params = client->get( )-t_comp_params.
      LOOP AT t_params INTO s_param.
        IF text IS NOT INITIAL.
          text = text && ` / `.
        ENDIF.
        text = |{ text }{ s_param-n } = { s_param-v }|.
      ENDLOOP.
      IF text IS INITIAL.
        client->message_box_display( `The tile passed no startup parameters` ).
      ELSE.
        client->message_box_display( |Startup parameters: { text }| ).
      ENDIF.

    ENDIF.

  ENDMETHOD.


  METHOD view_display.

    DATA view TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA page TYPE REF TO /z2ui5/cl_ui5_view_builder.
    view = /z2ui5/cl_ui5_view_builder=>factory(
        )->ele( n = `View` ns = `mvc`
            )->a( n = `displayBlock` v = `true`
            )->a( n = `height`       v = `100%`
            )->a( n = `xmlns`        v = `sap.m`
            )->a( n = `xmlns:mvc`    v = `sap.ui.core.mvc`
            )->a( n = `xmlns:form`   v = `sap.ui.layout.form` ).
    page = view->ele( `Shell`
        )->ele( `Page`
            )->a( n = `showHeader` b = abap_false ).
    page->tag( `MessageStrip`
        )->a( n = `text`     v = `Reads the startup parameters the Fiori Launchpad passed to this app ` &&
                   `tile (the ComponentData) via client->get( )-t_comp_params - start the ` &&
                   `tile with URL parameters to see them. Only works inside a launchpad.`
        )->a( n = `type`     v = `Information`
        )->a( n = `showIcon` b = abap_true
        )->a( n = `class`    v = `sapUiSmallMargin` ).
    page->ele( n = `SimpleForm` ns = `form`
        )->a( n = `title`    v = `Launchpad - Read Startup Parameters`
        )->a( n = `editable` b = abap_true
        )->ele( n = `content` ns = `form`
            )->tag( `Label`
                )->a( n = `text` v = ``
            )->tag( `Button`
                )->a( n = `press` v = client->_event( `READ_PARAMS` )
                )->a( n = `text`  v = `Read Parameters`
            )->tag( `Label`
                )->a( n = `text` v = ``
            )->tag( `Button`
                )->a( n = `press`   v = client->_event_nav_app_leave( )
                )->a( n = `text`    v = `Go Back`
                )->a( n = `visible` b = client->check_app_prev_stack( ) ).

    client->view_display( view->stringify( ) ).

  ENDMETHOD.

ENDCLASS.
