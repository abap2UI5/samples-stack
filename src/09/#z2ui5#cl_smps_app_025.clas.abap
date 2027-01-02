" @keywords launchpad fiori flp url intent semantic object action link cl_lsapi_manager open_new_tab
" @summary Builds the URL of a launchpad app from semantic object, action and parameters - through cl_lsapi_manager where the system has it, as an intent URL of its own where it does not
"! <p class="shorttext synchronized">Launchpad - Build the URL of a Launchpad App</p>
"! A link into the launchpad is an intent - semantic object, action and
"! parameters behind the hash of the launchpad URL:
"!
"!     /sap/bc/ui2/flp#SalesOrder-display?SalesOrder=42
"!
"! On-premise the class cl_lsapi_manager builds it, the system alias and the
"! launchpad address of the system included:
"!
"!     DATA(url) = cl_lsapi_manager=>create_flp_url(
"!         object     = 'SalesOrder'
"!         action     = 'display'
"!         parameters = VALUE #( ( name = 'SalesOrder' value = '42' ) ) ).
"!
"! The class is not on every system - not on ABAP Cloud, not on older
"! releases - so the sample calls it by name and reads its signature at
"! runtime with RTTI. Where it is missing, the sample builds the intent URL
"! itself. Either way the URL opens in a new tab - as long as it is on the
"! host of this page: cs_event-open_new_tab refuses any other with an error
"! box, so a launchpad that runs on a host of its own needs a link instead.
CLASS /z2ui5/cl_smps_app_025 DEFINITION PUBLIC.

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_app.

    DATA semantic_object TYPE string.
    DATA action          TYPE string.

    TYPES:
      BEGIN OF ty_s_param,
        name  TYPE string,
        value TYPE string,
      END OF ty_s_param.
    TYPES ty_t_param TYPE STANDARD TABLE OF ty_s_param WITH DEFAULT KEY.
    DATA t_params TYPE ty_t_param.

    "! the URL the last press built, and who built it
    DATA url     TYPE string.
    DATA builder TYPE string.

  PROTECTED SECTION.
    DATA client TYPE REF TO /z2ui5/if_client.

    METHODS view_display.

    "! cl_lsapi_manager=>create_flp_url( ), called by name - empty when the
    "! class or the method is not on this system or does not answer
    METHODS url_by_lsapi
      RETURNING
        VALUE(result) TYPE string.

    "! the intent URL built here, for a system without cl_lsapi_manager - with
    "! the launchpad path of an on-premise system
    METHODS url_by_intent
      RETURNING
        VALUE(result) TYPE string.

    METHODS on_event.

  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_smps_app_025 IMPLEMENTATION.

  METHOD /z2ui5/if_app~main.
      DATA temp1 TYPE /z2ui5/cl_smps_app_025=>ty_t_param.
      DATA temp2 LIKE LINE OF temp1.

    me->client = client.
    IF client->check_on_init( ) IS NOT INITIAL.
      semantic_object = `SalesOrder`.
      action          = `display`.
      CLEAR temp1.
      temp2-name = `SalesOrder`.
      temp2-value = `42`.
      INSERT temp2 INTO TABLE temp1.
      t_params = temp1.
      view_display( ).
    ELSEIF client->check_on_navigated( ) IS NOT INITIAL.
      view_display( ).
    ELSEIF client->check_on_event( ) IS NOT INITIAL.
      on_event( ).
    ENDIF.

  ENDMETHOD.


  METHOD view_display.

    DATA view TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA page TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA table TYPE REF TO /z2ui5/cl_ui5_view_builder.
    view = /z2ui5/cl_ui5_view_builder=>factory(
        )->ele( n = `View` ns = `mvc`
            )->a( n = `displayBlock` v = `true`
            )->a( n = `height`       v = `100%`
            )->a( n = `xmlns`        v = `sap.m`
            )->a( n = `xmlns:mvc`    v = `sap.ui.core.mvc`
            )->a( n = `xmlns:form`   v = `sap.ui.layout.form` ).
    page = view->ele( `Shell`
        )->ele( `Page`
            )->a( n = `title`          v = `abap2UI5 - Launchpad - Build the URL of a Launchpad App`
            )->a( n = `showNavButton`  b = client->check_app_prev_stack( )
            )->a( n = `navButtonPress` v = client->_event_nav_app_leave( ) ).

    page->tag( `MessageStrip`
        )->a( n = `text`     v = `Semantic object, action and parameters make the intent of a launchpad app. Build URL ` &&
                                 `asks cl_lsapi_manager where the system has it and builds the intent URL itself where ` &&
                                 `it does not - Open opens the result in a new tab.`
        )->a( n = `type`     v = `Information`
        )->a( n = `showIcon` b = abap_true
        )->a( n = `class`    v = `sapUiSmallMargin` ).

    page->ele( n = `SimpleForm` ns = `form`
        )->a( n = `title`    v = `The intent`
        )->a( n = `editable` b = abap_true
        )->ele( n = `content` ns = `form`
            )->tag( `Label`
                )->a( n = `text` v = `Semantic Object`
            )->tag( `Input`
                )->a( n = `value` v = client->_bind( semantic_object )
            )->tag( `Label`
                )->a( n = `text` v = `Action`
            )->tag( `Input`
                )->a( n = `value` v = client->_bind( action ) ).

    table = page->ele( `Table`
        )->a( n = `items` v = client->_bind( t_params ) ).
    table->ele( `headerToolbar`
        )->ele( `Toolbar`
            )->tag( `Title`
                )->a( n = `text` v = `Parameters`
            )->tag( `ToolbarSpacer`
            )->tag( `Button`
                )->a( n = `press`   v = client->_event( `ADD` )
                )->a( n = `icon`    v = `sap-icon://add`
                )->a( n = `tooltip` v = `Add Parameter`
            )->tag( `Button`
                )->a( n = `press`   v = client->_event( `REMOVE` )
                )->a( n = `icon`    v = `sap-icon://less`
                )->a( n = `tooltip` v = `Remove Last Parameter` ).
    table->ele( `columns`
        )->ele( `Column`
            )->tag( `Text`
                )->a( n = `text` v = `Name`
        )->end(
        )->ele( `Column`
            )->tag( `Text`
                )->a( n = `text` v = `Value` ).
    table->ele( `items`
        )->ele( `ColumnListItem`
            )->ele( `cells`
                )->tag( `Input`
                    )->a( n = `value` v = `{NAME}`
                )->tag( `Input`
                    )->a( n = `value` v = `{VALUE}` ).

    page->ele( n = `SimpleForm` ns = `form`
        )->a( n = `title`    v = `The URL`
        )->a( n = `editable` b = abap_false
        )->ele( n = `content` ns = `form`
            )->tag( `Label`
                )->a( n = `text` v = `URL`
            )->tag( `Text`
                )->a( n = `text` v = client->_bind( url )
            )->tag( `Label`
                )->a( n = `text` v = `Built by`
            )->tag( `Text`
                )->a( n = `text` v = client->_bind( builder ) ).

    page->ele( `footer`
        )->ele( `OverflowToolbar`
            )->tag( `ToolbarSpacer`
            )->tag( `Button`
                )->a( n = `press` v = client->_event( `BUILD` )
                )->a( n = `text`  v = `Build URL`
            )->tag( `Button`
                )->a( n = `press` v = client->_event( `OPEN` )
                )->a( n = `text`  v = `Open`
                )->a( n = `icon`  v = `sap-icon://action`
                )->a( n = `type`  v = `Emphasized` ).

    client->view_display( view->stringify( ) ).

  ENDMETHOD.


  METHOD on_event.
          DATA temp3 TYPE string_table.
        DATA temp5 TYPE /z2ui5/cl_smps_app_025=>ty_s_param.

    CASE client->get_event( ).

      WHEN `BUILD` OR `OPEN`.
        " an intent without one of the two is no intent - `#-display` opens
        " nothing in any launchpad
        IF semantic_object IS INITIAL OR action IS INITIAL.
          client->message_box_display( text = `Fill semantic object and action first` type = `error` ).
          RETURN.
        ENDIF.

        url = url_by_lsapi( ).
        builder = `cl_lsapi_manager=>create_flp_url( )`.
        IF url IS INITIAL.
          url = url_by_intent( ).
          builder = `the intent URL of the sample - cl_lsapi_manager is not on this system or returned no URL`.
        ENDIF.

        IF client->get_event( ) = `OPEN`.
          CLEAR temp3.
          INSERT url INTO TABLE temp3.
          client->follow_up_action( val   = client->cs_event-open_new_tab
                                    t_arg = temp3 ).
        ENDIF.

      WHEN `ADD`.
        CLEAR temp5.
        INSERT temp5 INTO TABLE t_params.

      WHEN `REMOVE`.
        " DELETE ... INDEX 0 is a runtime error - the button stays pressable
        " on an empty list
        IF t_params IS NOT INITIAL.
          DELETE t_params INDEX lines( t_params ).
        ENDIF.

    ENDCASE.

  ENDMETHOD.


  METHOD url_by_lsapi.

    CONSTANTS class_name  TYPE string VALUE `CL_LSAPI_MANAGER`.
    CONSTANTS method_name TYPE abap_methname VALUE `CREATE_FLP_URL`.

    DATA descr     TYPE REF TO cl_abap_typedescr.
    DATA t_ptab    TYPE abap_parmbind_tab.
    DATA value_ref TYPE REF TO data.
    DATA instance  TYPE REF TO object.
    FIELD-SYMBOLS <value> TYPE any.
    FIELD-SYMBOLS <table> TYPE STANDARD TABLE.
    FIELD-SYMBOLS <row>   TYPE any.
    FIELD-SYMBOLS <comp>  TYPE any.
    DATA temp6 TYPE REF TO cl_abap_objectdescr.
    DATA class_descr LIKE temp6.
    DATA temp7 TYPE abap_methdescr.
    DATA temp8 TYPE abap_methdescr.
    DATA s_method LIKE temp7.
        DATA s_param LIKE LINE OF s_method-parameters.
          DATA type TYPE REF TO cl_abap_datadescr.
              DATA s_nav_param LIKE LINE OF t_params.
          DATA temp9 TYPE abap_parmbind.
          DATA temp1 LIKE temp9-kind.
        DATA s_ptab LIKE LINE OF t_ptab.

    " is the class on this system at all - a type that is not there is an
    " exception of describe_by_name, not a syntax error of this class
    cl_abap_typedescr=>describe_by_name( EXPORTING  p_name         = class_name
                                         RECEIVING  p_descr_ref    = descr
                                         EXCEPTIONS type_not_found = 1
                                                    OTHERS         = 2 ).
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.

    temp6 ?= descr.
    class_descr = temp6.
    CLEAR temp7.
    READ TABLE class_descr->methods INTO temp8 WITH KEY name = method_name.
    IF sy-subrc = 0.
      temp7 = temp8.
    ENDIF.
    s_method = temp7.
    IF s_method IS INITIAL.
      RETURN.
    ENDIF.

    TRY.
        " one entry per parameter of the method, typed exactly as the method
        " declares it - the names and types come from the system, not from
        " this sample
        LOOP AT s_method-parameters INTO s_param.

          class_descr->get_method_parameter_type( EXPORTING  p_method_name       = method_name
                                                             p_parameter_name    = s_param-name
                                                  RECEIVING  p_descr_ref         = type
                                                  EXCEPTIONS parameter_not_found = 1
                                                             method_not_found    = 2
                                                             OTHERS              = 3 ).
          IF sy-subrc <> 0.
            CONTINUE.
          ENDIF.
          CREATE DATA value_ref TYPE HANDLE type.
          ASSIGN value_ref->* TO <value>.

          CASE s_param-name.
            WHEN 'OBJECT'.
              <value> = semantic_object.
            WHEN 'ACTION'.
              <value> = action.
            WHEN 'PARAMETERS'.
              " a table of name/value pairs - filled by component name, so
              " its row type may be whatever the system declares
              ASSIGN value_ref->* TO <table>.
              LOOP AT t_params INTO s_nav_param WHERE name IS NOT INITIAL.
                INSERT INITIAL LINE INTO TABLE <table> ASSIGNING <row>.
                ASSIGN COMPONENT 'NAME' OF STRUCTURE <row> TO <comp>.
                IF sy-subrc = 0.
                  <comp> = s_nav_param-name.
                ENDIF.
                ASSIGN COMPONENT 'VALUE' OF STRUCTURE <row> TO <comp>.
                IF sy-subrc = 0.
                  <comp> = s_nav_param-value.
                ENDIF.
              ENDLOOP.
            WHEN OTHERS.
              " a parameter this sample does not fill - an optional one is
              " left out, a mandatory one goes in initial
              IF s_param-is_optional = abap_true AND s_param-parm_kind <> cl_abap_objectdescr=>returning.
                CONTINUE.
              ENDIF.
          ENDCASE.

          " the kind from the CALLER's side: what the method imports, the
          " caller exports - and a RETURNING value is received
          CLEAR temp9.
          temp9-name = s_param-name.
          CASE s_param-parm_kind.
            WHEN cl_abap_objectdescr=>importing.
              temp1 = cl_abap_objectdescr=>exporting.
            WHEN cl_abap_objectdescr=>exporting.
              temp1 = cl_abap_objectdescr=>importing.
            WHEN cl_abap_objectdescr=>changing.
              temp1 = cl_abap_objectdescr=>changing.
            WHEN OTHERS.
              temp1 = cl_abap_objectdescr=>receiving.
          ENDCASE.
          temp9-kind = temp1.
          temp9-value = value_ref.
          INSERT temp9 INTO TABLE t_ptab.

        ENDLOOP.

        IF s_method-is_class = abap_true.
          CALL METHOD (class_name)=>(method_name)
            PARAMETER-TABLE t_ptab.
        ELSE.
          CALL METHOD (class_name)=>('GET_INSTANCE')
            RECEIVING
              result = instance.
          CALL METHOD instance->(method_name)
            PARAMETER-TABLE t_ptab.
        ENDIF.

        " the URL is whatever the method hands back
        LOOP AT t_ptab INTO s_ptab WHERE kind = cl_abap_objectdescr=>receiving.
          ASSIGN s_ptab-value->* TO <value>.
          result = <value>.
        ENDLOOP.

      CATCH cx_root.
        " the method exists but does not answer the way this sample asks -
        " the intent URL of the sample takes over
        CLEAR result.
    ENDTRY.

  ENDMETHOD.


  METHOD url_by_intent.

    " #<semantic object>-<action>?<name>=<value>&... behind the launchpad of
    " this system - every part of it URL-encoded, the object and the action
    " too: all of them are typed by the user. /sap/bc/ui2/flp is where an
    " on-premise system serves its launchpad; an ABAP Cloud system serves it
    " under /ui, so there this path is the one thing to change
    DATA temp10 TYPE string_table.
    DATA s_param LIKE LINE OF t_params.
      DATA temp2 LIKE LINE OF temp10.
    DATA query TYPE string.
    CLEAR temp10.
    LOOP AT t_params INTO s_param WHERE name IS NOT INITIAL.
      temp2 = |{ escape( val = s_param-name format = cl_abap_format=>e_url_full ) }={
escape( val = s_param-value format = cl_abap_format=>e_url_full ) }|.
      INSERT temp2 INTO TABLE temp10.
    ENDLOOP.
    query = concat_lines_of(
        table = temp10
        sep   = `&` ).

    result = |/sap/bc/ui2/flp#{ escape( val = semantic_object format = cl_abap_format=>e_url_full ) }-{
                                escape( val = action format = cl_abap_format=>e_url_full ) }|.
    IF query IS NOT INITIAL.
      result = |{ result }?{ query }|.
    ENDIF.

  ENDMETHOD.

ENDCLASS.
