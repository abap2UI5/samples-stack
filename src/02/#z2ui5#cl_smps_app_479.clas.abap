" @keywords smartchart navpopover semanticobjectcontroller chart semantic object navigation
" @summary an analytical service - you supply the path
CLASS /z2ui5/cl_smps_app_479 DEFINITION PUBLIC.

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_app.

  PROTECTED SECTION.
    " THE PATH AND THE ENTITY SET ARE PLACEHOLDERS AND BOTH MUST BE REPLACED - the
    " app shows an empty chart until they name a real service and one of its sets.
    " Unlike the other smart control demos, a SmartChart cannot fall back to the
    " Gateway demo service GWSAMPLE_BASIC: it needs an ANALYTICAL OData V2
    " service - properties marked sap:aggregation-role dimension/measure plus the
    " UI.Chart annotation the chart layout comes from. No such service is part of
    " any standard system, so there is no honest default to ship here; enter the
    " analytical service of your system and its entity set that carries the
    " dimensions and measures.
    CONSTANTS c_odata_service TYPE string VALUE `/sap/opu/odata/sap/<YOUR_ANALYTICAL_SERVICE>/`.
    CONSTANTS c_entity_set    TYPE string VALUE `Products`.

    DATA client TYPE REF TO /z2ui5/if_client.

    METHODS view_display.

  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_smps_app_479 IMPLEMENTATION.

  METHOD /z2ui5/if_app~main.
      DATA text TYPE string.

    me->client = client.
    IF client->check_on_navigated( ) IS NOT INITIAL.
      view_display( ).
    ELSEIF client->check_on_event( `NAV_TARGETS_OBTAINED` ) IS NOT INITIAL.
      " The tutorial answers this event by composing the navigation popover
      " imperatively, with links and a form of its own. That is frontend
      " construction of controls, which a thin frontend does not express - the
      " wire stays, and the popover keeps its default content.
      "
      " It opens at all only because the SmartChart opens it by itself: on a
      " plain SmartLink, whoever registers this event has to call the show
      " function it carries, so the same wire there would keep the popover shut
      client->message_toast_display( `Navigation targets obtained` ).

    ELSEIF client->check_on_event( `NAVIGATE` ) IS NOT INITIAL.

      text = client->get_event_arg( ).

      IF text <> `Homepage`.
        client->message_box_display( text  = |{ text } has been pressed|
                                     type  = `information`
                                     title = `SmartChart demo` ).
      ENDIF.

    ENDIF.

  ENDMETHOD.


  METHOD view_display.

    DATA view TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA page TYPE REF TO /z2ui5/cl_ui5_view_builder.
    view = /z2ui5/cl_ui5_view_builder=>factory(
        )->ele( n = `View` ns = `mvc`
            )->a( n = `displayBlock`     v = `true`
            )->a( n = `height`           v = `100%`
            )->a( n = `xmlns`            v = `sap.m`
            )->a( n = `xmlns:mvc`        v = `sap.ui.core.mvc`
            )->a( n = `xmlns:navpopover` v = `sap.ui.comp.navpopover`
            )->a( n = `xmlns:smartChart` v = `sap.ui.comp.smartchart` ).

    page = view->ele( `Shell`
        )->ele( `Page`
            )->a( n = `title`          v = `abap2UI5 - Smart Controls - SmartChart`
            )->a( n = `showNavButton`  b = client->check_app_prev_stack( )
            )->a( n = `navButtonPress` v = client->_event_nav_app_leave( ) ).

    " The chart, its dimensions/measures and the personalization dialog are all
    " metadata-driven. Selecting a data point whose dimension is annotated with a
    " semantic object enables the chart's navigation button; its popover lists the
    " targets the SAP Fiori launchpad knows for that object, and the
    " SemanticObjectController reports the two events back here.
    page->ele( n = `SmartChart` ns = `smartChart`
        )->a( n = `enableAutoBinding`       b = abap_true
        )->a( n = `entitySet`               v = c_entity_set
        )->a( n = `useVariantManagement`    b = abap_true
        )->a( n = `persistencyKey`          v = `SmartChart_Explored`
        )->a( n = `useChartPersonalisation` b = abap_true
        )->a( n = `header`                  v = `Products`
        )->ele( n = `semanticObjectController` ns = `smartChart`
            )->ele( n = `SemanticObjectController` ns = `navpopover`
                )->a( n = `navigationTargetsObtained` v = client->_event( `NAV_TARGETS_OBTAINED` )
                )->a( n = `navigate`                  v = client->_event( val = `NAVIGATE`
                                                                                        arg = `${$parameters>/text}` ) ).

    client->view_display( val = view->stringify( ) switch_default_model_path = c_odata_service ).

  ENDMETHOD.

ENDCLASS.
