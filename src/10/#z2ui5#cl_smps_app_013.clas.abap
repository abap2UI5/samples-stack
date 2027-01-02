" @keywords ai llm chat settings configuration destination sm59 islm
" @summary where the two AI samples get their model from - provider, destination, model and key, saved once and tested with one press
"! <p class="shorttext synchronized">AI / LLM - Settings and Connection Test</p>
"! The configuration screen of package 10: which provider, which destination,
"! which model, which key - and a Test button that sends one message and
"! shows what came back. Z2UI5_CL_SMPS_APP_014 (chat) and
"! Z2UI5_CL_SMPS_APP_015 (summarize a table) read what is saved here.
"!
"! Nothing of it is in the code. The endpoint is a destination of the system
"! - SM59 on Standard, the BTP destination service on ABAP Cloud, an
"! intelligent scenario for SAP's ABAP AI SDK - and model, token limit, path
"! and key are one row of Z2UI5_T_SAI (Z2UI5_CL_SMPS_LLM_FACTORY).
"!
"! The API key is WRITE-ONLY on this screen: it is never read back into the
"! view model, so it never reaches a browser after it was typed, and a typed
"! key is forgotten at the end of the request that used it (a test, a save).
"! The stored key is used only for the provider, destination and request
"! path it was saved with - another target asks for the key again. Leave it
"! empty when the destination or a gateway in front of the provider adds the
"! header - that is the better place for a secret than a table, which
"! anybody with a data browser can read. And put an AUTHORITY-CHECK at the
"! top of main( ) before anybody but you can reach this class: whoever
"! starts it can change the setup for everybody, and an ICF node or a role
"! cannot protect one class - the browser names the class to start.
CLASS /z2ui5/cl_smps_app_013 DEFINITION PUBLIC.

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_app.

    DATA provider TYPE string.
    DATA destination TYPE string.
    DATA model TYPE string.
    DATA max_tokens TYPE i.
    DATA uri_path TYPE string.
    "! what was TYPED - empty on every display, see the class documentation
    DATA api_key TYPE string.
    DATA key_placeholder TYPE string.
    DATA key_stored TYPE abap_bool.
    DATA key_remove TYPE abap_bool.

    DATA transport_text TYPE string.
    DATA result_text TYPE string.
    "! bound to a MessageType, which UI5 validates even while the strip is
    "! hidden - an empty string terminates the app on the first display
    DATA result_type TYPE string VALUE `Information`.
    DATA result_visible TYPE abap_bool.

  PROTECTED SECTION.
    DATA client TYPE REF TO /z2ui5/if_client.

    METHODS view_display.
    METHODS on_event.
    METHODS model_init.

    "! the configuration as the form describes it - the stored key unless a
    "! new one was typed or the stored one is to be removed. The stored key
    "! goes only where it was saved for: with another provider, destination
    "! or request path in the form it has to be typed again.
    METHODS config_from_form
      RETURNING
        VALUE(result) TYPE /z2ui5/cl_smps_llm_factory=>ty_s_config
      RAISING
        /z2ui5/cx_smps_llm.

    "! forgets the typed key once the request used it, and answers the
    "! sentence that says so - empty when no key was typed
    METHODS key_forget
      RETURNING
        VALUE(result) TYPE string.

    METHODS on_save.
    METHODS on_test.

  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_smps_app_013 IMPLEMENTATION.

  METHOD /z2ui5/if_app~main.

    me->client = client.
    IF client->check_on_init( ) IS NOT INITIAL.
      model_init( ).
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
    DATA form TYPE REF TO /z2ui5/cl_ui5_view_builder.
    view = /z2ui5/cl_ui5_view_builder=>factory(
        )->ele( n = `View` ns = `mvc`
            )->a( n = `displayBlock` v = `true`
            )->a( n = `height`       v = `100%`
            )->a( n = `xmlns`        v = `sap.m`
            )->a( n = `xmlns:mvc`    v = `sap.ui.core.mvc`
            )->a( n = `xmlns:core`   v = `sap.ui.core`
            )->a( n = `xmlns:form`   v = `sap.ui.layout.form` ).

    page = view->ele( `Shell`
        )->ele( `Page`
            )->a( n = `title`          v = `abap2UI5 - AI / LLM - Settings`
            )->a( n = `showNavButton`  b = client->check_app_prev_stack( )
            )->a( n = `navButtonPress` v = client->_event_nav_app_leave( ) ).

    page->tag( `MessageStrip`
        )->a( n = `text`     v = `Where the AI samples of this package get their model from. The endpoint is a ` &&
                                 `destination of this system, everything else is saved here - nothing is in the ` &&
                                 `code. Test sends one message with what the form says, saved or not.`
        )->a( n = `showIcon` v = `true`
        )->a( n = `class`    v = `sapUiSmallMargin` ).

    page->tag( `MessageStrip`
        )->a( n = `text`     v = client->_bind( transport_text )
        )->a( n = `type`     v = `Information`
        )->a( n = `showIcon` v = `true`
        )->a( n = `class`    v = `sapUiSmallMarginBeginEnd` ).

    form = page->ele( n = `SimpleForm` ns = `form`
        )->a( n = `editable` v = `true`
        )->a( n = `layout`   v = `ResponsiveGridLayout`
        )->ele( n = `content` ns = `form` ).

    form->tag( `Label`
        )->a( n = `text` v = `Provider`
        )->ele( `Select`
            )->a( n = `selectedKey` v = client->_bind( provider )
            )->ele( `items`
                )->tag( n = `Item` ns = `core`
                    )->a( n = `key`  v = /z2ui5/cl_smps_llm_factory=>cs_provider-anthropic
                    )->a( n = `text` v = `Anthropic Messages API`
                )->tag( n = `Item` ns = `core`
                    )->a( n = `key`  v = /z2ui5/cl_smps_llm_factory=>cs_provider-openai
                    )->a( n = `text` v = `OpenAI-compatible Chat Completions`
                )->tag( n = `Item` ns = `core`
                    )->a( n = `key`  v = /z2ui5/cl_smps_llm_factory=>cs_provider-islm
                    )->a( n = `text` v = `SAP ABAP AI SDK (ISLM)` ).

    form->tag( `Label`
        )->a( n = `text` v = `Destination`
        )->tag( `Input`
            )->a( n = `value`       v = client->_bind( destination )
            )->a( n = `maxLength`   v = `100`
            )->a( n = `placeholder` v = `SM59 destination, BTP destination or intelligent scenario`
        )->tag( `Label`
            )->a( n = `text` v = `Model`
        )->tag( `Input`
            )->a( n = `value`       v = client->_bind( model )
            )->a( n = `maxLength`   v = `100`
            )->a( n = `placeholder` v = `the model id exactly as your provider spells it - empty for ISLM`
        )->tag( `Label`
            )->a( n = `text` v = `Max Tokens`
        )->tag( `Input`
            )->a( n = `value` v = client->_bind( max_tokens )
            )->a( n = `type`  v = `Number`
        )->tag( `Label`
            )->a( n = `text` v = `Request Path`
        )->tag( `Input`
            )->a( n = `value`       v = client->_bind( uri_path )
            )->a( n = `maxLength`   v = `255`
            )->a( n = `placeholder` v = `empty for /v1/messages or /v1/chat/completions`
        )->tag( `Label`
            )->a( n = `text` v = `API Key`
        )->tag( `Input`
            )->a( n = `value`       v = client->_bind( api_key )
            )->a( n = `type`        v = `Password`
            )->a( n = `placeholder` v = client->_bind( key_placeholder )
        )->tag( `Label`
        )->tag( `CheckBox`
            )->a( n = `text`     v = `Remove the stored key`
            )->a( n = `selected` v = client->_bind( key_remove )
            )->a( n = `visible`  v = client->_bind( key_stored ) ).

    page->tag( `MessageStrip`
        )->a( n = `text`     v = client->_bind( result_text )
        )->a( n = `type`     v = client->_bind( result_type )
        )->a( n = `visible`  v = client->_bind( result_visible )
        )->a( n = `showIcon` v = `true`
        )->a( n = `class`    v = `sapUiSmallMargin` ).

    page->ele( `footer`
        )->ele( `OverflowToolbar`
            )->tag( `ToolbarSpacer`
            )->tag( `Button`
                )->a( n = `text`  v = `Test Connection`
                )->a( n = `icon`  v = `sap-icon://connected`
                )->a( n = `press` v = client->_event( `TEST` )
            )->tag( `Button`
                )->a( n = `text`  v = `Save`
                )->a( n = `type`  v = `Emphasized`
                )->a( n = `press` v = client->_event( `SAVE` ) ).

    client->view_display( view->stringify( ) ).

  ENDMETHOD.


  METHOD on_event.

    CASE client->get_event( ).

      WHEN `SAVE`.
        on_save( ).

      WHEN `TEST`.
        on_test( ).

    ENDCASE.

  ENDMETHOD.


  METHOD on_save.
        DATA error TYPE REF TO /z2ui5/cx_smps_llm.

    TRY.
        /z2ui5/cl_smps_llm_factory=>config_save( config_from_form( ) ).
        model_init( ).
        " the strip reported an earlier test or a failed save - neither is
        " true of the configuration that was just saved
        CLEAR result_text.
        result_type    = `Information`.
        result_visible = abap_false.
        client->message_toast_display( `Settings saved` ).

      CATCH /z2ui5/cx_smps_llm INTO error.
        result_text    = condense( |{ error->get_text( ) } { key_forget( ) }| ).
        result_type    = `Error`.
        result_visible = abap_true.
    ENDTRY.

  ENDMETHOD.


  METHOD on_test.
        DATA llm TYPE REF TO /z2ui5/if_smps_llm.
        DATA temp1 TYPE /z2ui5/if_smps_llm=>ty_t_message.
        DATA temp2 LIKE LINE OF temp1.
        DATA answer TYPE string.
        DATA error TYPE REF TO /z2ui5/cx_smps_llm.

    " what the FORM says, saved or not - testing before saving is the point
    TRY.
        llm = /z2ui5/cl_smps_llm_factory=>create( config_from_form( ) ).
        CLEAR temp1.
        temp2-role = /z2ui5/if_smps_llm=>cs_role-user.
        temp2-content = `Say hello to an ABAP developer.`.
        INSERT temp2 INTO TABLE temp1.
        answer = llm->chat( system   = `You are a connection test. Answer with one short sentence.`
                                  messages = temp1 ).
        result_text = |The model answered: { answer }|.
        result_type = `Success`.

      CATCH /z2ui5/cx_smps_llm INTO error.
        result_text = error->get_text( ).
        result_type = `Error`.
    ENDTRY.

    result_text    = condense( |{ result_text } { key_forget( ) }| ).
    result_visible = abap_true.

  ENDMETHOD.


  METHOD config_from_form.

    DATA stored TYPE /z2ui5/cl_smps_llm_factory=>ty_s_config.
    stored = /z2ui5/cl_smps_llm_factory=>config_read( ).

    CLEAR result.
    result-provider = provider.
    result-destination = condense( destination ).
    result-model = condense( model ).
    result-max_tokens = max_tokens.
    result-uri_path = condense( uri_path ).
    result-api_key = stored-api_key.

    IF api_key IS NOT INITIAL.
      result-api_key = condense( api_key ).
      " the column of Z2UI5_T_SAI ends there, and the save would cut the rest
      " off without a word: a key that passed the test fails in the samples.
      " No maxLength on the field - it cuts a pasted key just as silently
      IF strlen( result-api_key ) > 255.
        /z2ui5/cx_smps_llm=>raise( |The key has { strlen( result-api_key ) } characters, at most 255 can be stored. | &&
                                  |Let the destination or a gateway add a longer one.| ).
      ENDIF.
    ELSEIF key_remove = abap_true.
      CLEAR result-api_key.
    ELSEIF stored-api_key IS NOT INITIAL
       AND ( result-provider    <> stored-provider
          OR result-destination <> stored-destination
          OR result-uri_path    <> stored-uri_path ).
      " Test Connection sends the key wherever the form points. Without this
      " check, whoever reaches this screen could name another destination
      " and have the stored key delivered there - without ever seeing it.
      /z2ui5/cx_smps_llm=>raise( `The stored key was saved for another provider, destination or request path. ` &&
                                `Type the key again, or tick "Remove the stored key".` ).
    ENDIF.

  ENDMETHOD.


  METHOD key_forget.

    " every attribute of the app goes into the abap2UI5 draft at the end of
    " the roundtrip and the bound ones back to the browser. A typed key is
    " needed for this one request only, so it does not outlive it.
    IF api_key IS INITIAL.
      RETURN.
    ENDIF.

    CLEAR api_key.
    result = `The key you typed was not kept - type it again before you save.`.

  ENDMETHOD.


  METHOD model_init.

    DATA config TYPE /z2ui5/cl_smps_llm_factory=>ty_s_config.
    DATA temp3 TYPE string.
    DATA temp4 TYPE i.
    DATA temp1 TYPE xsdboolean.
    DATA temp5 TYPE string.
    DATA transport TYPE string.
    DATA sm59 TYPE string.
    DATA cloud TYPE string.
    DATA islm TYPE string.
    DATA temp6 TYPE string.
    config = /z2ui5/cl_smps_llm_factory=>config_read( ).

    IF config-provider IS INITIAL.
      temp3 = /z2ui5/cl_smps_llm_factory=>cs_provider-anthropic.
    ELSE.
      temp3 = config-provider.
    ENDIF.
    provider    = temp3.
    destination = config-destination.
    model       = config-model.
    uri_path    = config-uri_path.
    IF config-max_tokens > 0.
      temp4 = config-max_tokens.
    ELSE.
      temp4 = /z2ui5/cl_smps_llm_factory=>default_max_tokens.
    ENDIF.
    max_tokens  = temp4.

    " the key itself stays on the server - the form only learns that there is one
    CLEAR api_key.
    CLEAR key_remove.
    temp1 = boolc( config-api_key IS NOT INITIAL ).
    key_stored      = temp1.
    IF key_stored = abap_true.
      temp5 = `a key is stored - type a new one to replace it`.
    ELSE.
      temp5 = `empty when the destination or a gateway adds the key`.
    ENDIF.
    key_placeholder = temp5.

    transport = /z2ui5/cl_smps_llm_factory=>transport_get( ).
    sm59 = /z2ui5/cl_smps_llm_factory=>class_name( /z2ui5/cl_smps_llm_factory=>cs_class-sm59 ).
    cloud = /z2ui5/cl_smps_llm_factory=>class_name( /z2ui5/cl_smps_llm_factory=>cs_class-cloud ).
    islm = /z2ui5/cl_smps_llm_factory=>class_name( /z2ui5/cl_smps_llm_factory=>cs_class-islm ).
    IF transport = sm59.
      temp6 = |This system calls out with { transport }: Destination is an SM59 destination of type G.|.
    ELSEIF transport = cloud.
      temp6 = |This system calls out with { transport }: Destination is a destination of the BTP | &&
|destination service (communication arrangement SAP_COM_0276).|.
    ELSE.
      temp6 = |No HTTP transport is active on this system - only the ABAP AI SDK (ISLM) can work here.|.
    ENDIF.
    transport_text = temp6.

    IF /z2ui5/cl_smps_llm_factory=>class_check( islm ) = abap_true.
      transport_text = |{ transport_text } The ABAP AI SDK is available too: for it, Destination is the intelligent scenario.|.
    ENDIF.

  ENDMETHOD.

ENDCLASS.
