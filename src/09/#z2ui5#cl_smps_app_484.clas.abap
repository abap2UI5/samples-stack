" @keywords launchpad fiori flp cross app navigation receiver intent
" @summary reads them back out of its startup parameters
CLASS /z2ui5/cl_smps_app_484 DEFINITION PUBLIC.

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_app.

    DATA product  TYPE string.
    DATA quantity TYPE string.

    DATA check_launchpad_active TYPE abap_bool.

  PROTECTED SECTION.
    DATA client TYPE REF TO /z2ui5/if_client.

    METHODS view_display.

  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_smps_app_484 IMPLEMENTATION.

  METHOD /z2ui5/if_app~main.

    me->client = client.

    " not the canonical chain: the launchpad flag and the startup parameters
    " are read ahead of it, on every roundtrip and not only on the first one
    check_launchpad_active = client->get( )-check_launchpad_active.

    product  = client->get_start_param( `PRODUCT` ).
    quantity = client->get_start_param( `QUANTITY` ).

    IF client->check_on_navigated( ) IS NOT INITIAL.
      view_display( ).
    ENDIF.

  ENDMETHOD.


  METHOD view_display.

    DATA view TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA page TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA temp2 TYPE xsdboolean.
    DATA temp1 TYPE string_table.
    view = /z2ui5/cl_ui5_view_builder=>factory(
        )->ele( n = `View` ns = `mvc`
            )->a( n = `displayBlock` v = `true`
            )->a( n = `height`       v = `100%`
            )->a( n = `xmlns`        v = `sap.m`
            )->a( n = `xmlns:mvc`    v = `sap.ui.core.mvc`
            )->a( n = `xmlns:form`   v = `sap.ui.layout.form` ).
    temp2 = boolc( client->get( )-check_launchpad_active = abap_false ).
    page = view->ele( `Shell`
        )->ele( `Page`
            )->a( n = `title`          v = `abap2UI5 - Launchpad - Cross-App Navigation (Receiver)`
            )->a( n = `showNavButton`  b = client->check_app_prev_stack( )
            )->a( n = `navButtonPress` v = client->_event_nav_app_leave( )
            )->a( n = `showHeader`     b = temp2 ).

    page->tag( `MessageStrip`
        )->a( n = `text`     v = `RECEIVER side of launchpad cross-app navigation: started via the sender ` &&
                   `tile (z2ui5_cl_smps_app_483), it reads the Product and Quantity values the ` &&
                   `sender handed over from its startup parameters (get_start_param) and shows ` &&
                   `them below. ` &&
                   `The button navigates back to the sender the same way. Only works inside ` &&
                   `a launchpad with both tiles configured.`
        )->a( n = `type`     v = `Information`
        )->a( n = `showIcon` b = abap_true
        )->a( n = `class`    v = `sapUiSmallMargin` ).

    CLEAR temp1.
    INSERT `{ semanticObject: "Z2UI5_CL_LP_SAMPLE_03",  action: "display" }` INTO TABLE temp1.
    page->ele( n = `SimpleForm` ns = `form`
        )->a( n = `title`    v = `Cross-App Navigation - Receiver`
        )->a( n = `editable` b = abap_true
        )->ele( n = `content` ns = `form`
            )->tag( `Label`
                )->a( n = `text` v = `Product (received navigation parameter)`
            )->tag( `Input`
                )->a( n = `enabled` b = abap_false
                )->a( n = `value`   v = client->_bind( product )
            )->tag( `Label`
                )->a( n = `text` v = `Quantity (received navigation parameter)`
            )->tag( `Input`
                )->a( n = `enabled` b = abap_false
                )->a( n = `value`   v = client->_bind( quantity )
            )->tag( `Label`
                )->a( n = `text` v = `Launchpad active`
            )->tag( `Input`
                )->a( n = `enabled` b = abap_false
                )->a( n = `value`   v = client->_bind( check_launchpad_active )
            )->tag( `Button`
                )->a( n = `press`   v = client->follow_up_action( client->cs_event-cross_app_nav_to_prev_app )
                )->a( n = `text`    v = `back to the previous app`
                )->a( n = `visible` b = check_launchpad_active
            )->tag( `Button`
                )->a( n = `press`   v = client->follow_up_action(
                    val   = client->cs_event-cross_app_nav_to_ext
                    t_arg = temp1 )
                )->a( n = `text`    v = `navigate to the sender app`
                )->a( n = `visible` b = check_launchpad_active ).

    client->view_display( view->stringify( ) ).

  ENDMETHOD.

ENDCLASS.
