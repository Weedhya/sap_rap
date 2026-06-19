CLASS lhc_hanport DEFINITION INHERITING FROM cl_abap_behavior_handler.

  PRIVATE SECTION.

    " Custom actions
    METHODS activate_han
      FOR MODIFY
      IMPORTING keys FOR ACTION HanPort~activate_han RESULT result.

    METHODS deactivate
      FOR MODIFY
      IMPORTING keys FOR ACTION HanPort~deactivate RESULT result.

    " Feature control — enables/disables buttons per row state
*    METHODS get_instance_features
*      FOR INSTANCE FEATURES
*      IMPORTING keys REQUEST requested_features FOR HanPort
*      RESULT result.

    " Global authorization
    METHODS get_global_authorizations
      FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR HanPort
      RESULT result.

    " Determinations
    METHODS setDefaultStatus
      FOR DETERMINE ON MODIFY
      IMPORTING keys FOR HanPort~setDefaultStatus.

    METHODS setHanPortId
      FOR DETERMINE ON MODIFY
      IMPORTING keys FOR HanPort~setHanPortId.

    " Validations
    METHODS validateInstallation
      FOR VALIDATE ON SAVE
      IMPORTING keys FOR HanPort~validateInstallation.

    METHODS validateStatus
      FOR VALIDATE ON SAVE
      IMPORTING keys FOR HanPort~validateStatus.

ENDCLASS.

CLASS lhc_hanport IMPLEMENTATION.

  METHOD get_global_authorizations.
    " Add authorization object checks here e.g. AUTHORITY-CHECK OBJECT ...
    " For now grant all operations

  ENDMETHOD.
"-----------------------------------------------------------------------
" ACTION: Activate HAN Port
"   - Only allowed when status is D (Deactivated) or E (Error)
"   - Sets status to A, records timestamp & user
"-----------------------------------------------------------------------
  METHOD activate_han.

    " Read current state of selected keys
    READ ENTITIES OF ZI_HAN_PORT_R IN LOCAL MODE
      ENTITY HanPort
        FIELDS ( HanStatus HanPortId )
        WITH CORRESPONDING #( keys )
      RESULT DATA(lt_han_ports)
      FAILED failed.

    " Prepare update payload
    DATA: lt_update  TYPE TABLE FOR UPDATE ZI_HAN_PORT_R\\HanPort.
*          lt_result  TYPE TABLE FOR ACTION RESULT ZI_HAN_PORT_R\\HanPort~activate.

    GET TIME STAMP FIELD DATA(lv_ts).

    LOOP AT lt_han_ports INTO DATA(ls_port).

      " Guard: only activate if currently Deactivated or Error
      IF ls_port-HanStatus = 'A' OR ls_port-HanStatus = 'P'.
        APPEND VALUE #(
          %tky        = ls_port-%tky
          %msg        = new_message_with_text(
                          severity = if_abap_behv_message=>severity-error
                          text     = |HAN Port { ls_port-HanPortId } is already active or pending. Cannot activate.|
                        )
        ) TO reported-hanport.
        CONTINUE.
      ENDIF.

      APPEND VALUE #(
        %tky               = ls_port-%tky
        HanStatus          = 'A'
        ActivationDttm     = lv_ts
        ActivatedBy        = sy-uname
        LastChangedBy      = sy-uname
        LastChangedAt      = lv_ts
        LocalLastChangedAt = lv_ts
      ) TO lt_update.

    ENDLOOP.

    " Apply update
    IF lt_update IS NOT INITIAL.
      MODIFY ENTITIES OF ZI_HAN_PORT_R IN LOCAL MODE
        ENTITY HanPort
          UPDATE FIELDS ( HanStatus ActivationDttm ActivatedBy
                          LastChangedBy LastChangedAt LocalLastChangedAt )
          WITH lt_update
        REPORTED DATA(lt_update_reported).

      reported = CORRESPONDING #( DEEP lt_update_reported ).
    ENDIF.

    " Read back updated state for result parameter
    READ ENTITIES OF ZI_HAN_PORT_R IN LOCAL MODE
      ENTITY HanPort
        ALL FIELDS WITH CORRESPONDING #( keys )
      RESULT DATA(lt_refreshed)
      FAILED failed.

    result = VALUE #(
      FOR ls IN lt_refreshed (
        %tky   = ls-%tky
        %param = ls
      )
    ).

    " Success message
    LOOP AT keys INTO DATA(lk).
      READ TABLE lt_han_ports INTO DATA(ls_orig)
        WITH KEY %tky = lk-%tky.
      IF sy-subrc = 0 AND ls_orig-HanStatus <> 'A' AND ls_orig-HanStatus <> 'P'.
        APPEND VALUE #(
          %tky = lk-%tky
          %msg = new_message_with_text(
                   severity = if_abap_behv_message=>severity-success
                   text     = |HAN Port { lk-HanPortId } activated successfully.|
                 )
        ) TO reported-hanport.
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

"-----------------------------------------------------------------------
" ACTION: Deactivate HAN Port
"   - Only allowed when status is A (Active)
"   - Sets status to D, records timestamp & user
"-----------------------------------------------------------------------
  METHOD deactivate.

    READ ENTITIES OF ZI_HAN_PORT_R IN LOCAL MODE
      ENTITY HanPort
        FIELDS ( HanStatus HanPortId )
        WITH CORRESPONDING #( keys )
      RESULT DATA(lt_han_ports)
      FAILED failed.

    DATA: lt_update TYPE TABLE FOR UPDATE ZI_HAN_PORT_R\\HanPort,
          lt_result TYPE TABLE FOR ACTION RESULT ZI_HAN_PORT_R\\HanPort~deactivate.

    GET TIME STAMP FIELD DATA(lv_ts).

    LOOP AT lt_han_ports INTO DATA(ls_port).

      IF ls_port-HanStatus = 'D'.
        APPEND VALUE #(
          %tky = ls_port-%tky
          %msg = new_message_with_text(
                   severity = if_abap_behv_message=>severity-error
                   text     = |HAN Port { ls_port-HanPortId } is already deactivated.|
                 )
        ) TO reported-hanport.
        CONTINUE.
      ENDIF.

      IF ls_port-HanStatus = 'P'.
        APPEND VALUE #(
          %tky = ls_port-%tky
          %msg = new_message_with_text(
                   severity = if_abap_behv_message=>severity-error
                   text     = |HAN Port { ls_port-HanPortId } is in Pending state. Resolve before deactivating.|
                 )
        ) TO reported-hanport.
        CONTINUE.
      ENDIF.

      APPEND VALUE #(
        %tky                = ls_port-%tky
        HanStatus           = 'D'
        DeactivationDttm    = lv_ts
        DeactivatedBy       = sy-uname
        LastChangedBy       = sy-uname
        LastChangedAt       = lv_ts
        LocalLastChangedAt  = lv_ts
      ) TO lt_update.

    ENDLOOP.

    IF lt_update IS NOT INITIAL.
      MODIFY ENTITIES OF ZI_HAN_PORT_R IN LOCAL MODE
        ENTITY HanPort
          UPDATE FIELDS ( HanStatus DeactivationDttm DeactivatedBy
                          LastChangedBy LastChangedAt LocalLastChangedAt )
          WITH lt_update
        REPORTED DATA(lt_update_reported).

      reported = CORRESPONDING #( DEEP lt_update_reported ).
    ENDIF.

    READ ENTITIES OF ZI_HAN_PORT_R IN LOCAL MODE
      ENTITY HanPort
        ALL FIELDS WITH CORRESPONDING #( keys )
      RESULT DATA(lt_refreshed)
      FAILED failed.

    result = VALUE #(
      FOR ls IN lt_refreshed (
        %tky   = ls-%tky
        %param = ls
      )
    ).

    LOOP AT keys INTO DATA(lk).
      READ TABLE lt_han_ports INTO DATA(ls_orig)
        WITH KEY %tky = lk-%tky.
      IF sy-subrc = 0 AND ls_orig-HanStatus = 'A'.
        APPEND VALUE #(
          %tky = lk-%tky
          %msg = new_message_with_text(
                   severity = if_abap_behv_message=>severity-success
                   text     = |HAN Port { lk-HanPortId } deactivated successfully.|
                 )
        ) TO reported-hanport.
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

"-----------------------------------------------------------------------
" INSTANCE FEATURES
"   Controls which buttons are enabled per row
"   Activate  → enabled only when status is D or E
"   Deactivate → enabled only when status is A
"-----------------------------------------------------------------------
*  METHOD get_instance_features.
*
*    READ ENTITIES OF ZI_HAN_PORT_R IN LOCAL MODE
*      ENTITY HanPort
*        FIELDS ( HanStatus )
*        WITH CORRESPONDING #( keys )
*      RESULT DATA(lt_ports)
*      FAILED failed.
*
*    result = VALUE #(
*      FOR ls IN lt_ports (
*        %tky = ls-%tky
*
*        " Activate button: enabled when D or E
*        %action-activate_han   = COND #(
*          WHEN ls-HanStatus = 'D' OR ls-HanStatus = 'E'
*          THEN if_abap_behv=>fc-o-enabled
*          ELSE if_abap_behv=>fc-o-disabled
*        )
*
*        " Deactivate button: enabled only when A
*        %action-deactivate = COND #(
*          WHEN ls-HanStatus = 'A'
*          THEN if_abap_behv=>fc-o-enabled
*          ELSE if_abap_behv=>fc-o-disabled
*        )
*      )
*    ).
*
*  ENDMETHOD.

"-----------------------------------------------------------------------
" GLOBAL AUTHORIZATION
"-----------------------------------------------------------------------


"-----------------------------------------------------------------------
" DETERMINATION: Set default status on create
"-----------------------------------------------------------------------
  METHOD setDefaultStatus.

    READ ENTITIES OF ZI_HAN_PORT_R IN LOCAL MODE
      ENTITY HanPort
        FIELDS ( HanStatus )
        WITH CORRESPONDING #( keys )
      RESULT DATA(lt_ports).

    DATA lt_update TYPE TABLE FOR UPDATE ZI_HAN_PORT_R\\HanPort.

    LOOP AT lt_ports INTO DATA(ls_port).
      IF ls_port-HanStatus IS INITIAL.
        APPEND VALUE #(
          %tky      = ls_port-%tky
          HanStatus = 'D'     "Default: Deactivated on create
        ) TO lt_update.
      ENDIF.
    ENDLOOP.

    MODIFY ENTITIES OF ZI_HAN_PORT_R IN LOCAL MODE
      ENTITY HanPort
        UPDATE FIELDS ( HanStatus )
        WITH lt_update
      REPORTED DATA(lt_reported).

    reported = CORRESPONDING #( DEEP lt_reported ).

  ENDMETHOD.

"-----------------------------------------------------------------------
" DETERMINATION: Generate HAN Port ID on create
"-----------------------------------------------------------------------
  METHOD setHanPortId.

    READ ENTITIES OF ZI_HAN_PORT_R IN LOCAL MODE
      ENTITY HanPort
        FIELDS ( HanPortId InstallationId )
        WITH CORRESPONDING #( keys )
      RESULT DATA(lt_ports).

    DATA lt_update TYPE TABLE FOR UPDATE ZI_HAN_PORT_R\\HanPort.

    LOOP AT lt_ports INTO DATA(ls_port).
      IF ls_port-HanPortId IS INITIAL.
        " Generate unique ID: HANP- + timestamp suffix
        GET TIME STAMP FIELD DATA(lv_ts).
        DATA(lv_new_id) = |HANP-{ lv_ts }|.
        lv_new_id = lv_new_id(14).    "Trim to 14 chars

        APPEND VALUE #(
          %tky      = ls_port-%tky
          HanPortId = lv_new_id
        ) TO lt_update.
      ENDIF.
    ENDLOOP.

    MODIFY ENTITIES OF ZI_HAN_PORT_R IN LOCAL MODE
      ENTITY HanPort
        UPDATE FIELDS ( HanPortId )
        WITH lt_update
      REPORTED DATA(lt_reported).

    reported = CORRESPONDING #( DEEP lt_reported ).

  ENDMETHOD.

"-----------------------------------------------------------------------
" VALIDATION: Check Installation ID is not initial
"-----------------------------------------------------------------------
  METHOD validateInstallation.

    READ ENTITIES OF ZI_HAN_PORT_R IN LOCAL MODE
      ENTITY HanPort
        FIELDS ( InstallationId HanPortId )
        WITH CORRESPONDING #( keys )
      RESULT DATA(lt_ports).

    LOOP AT lt_ports INTO DATA(ls_port).
      IF ls_port-InstallationId IS INITIAL.
        APPEND VALUE #(
          %tky = ls_port-%tky
          %msg = new_message_with_text(
                   severity = if_abap_behv_message=>severity-error
                   text     = |Installation ID must be provided for HAN Port { ls_port-HanPortId }.|
                 )
          %element-InstallationId = if_abap_behv=>mk-on
        ) TO reported-hanport.

        APPEND VALUE #( %tky = ls_port-%tky ) TO failed-hanport.
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

"-----------------------------------------------------------------------
" VALIDATION: Check Status value is valid
"-----------------------------------------------------------------------
  METHOD validateStatus.

    READ ENTITIES OF ZI_HAN_PORT_R IN LOCAL MODE
      ENTITY HanPort
        FIELDS ( HanStatus HanPortId )
        WITH CORRESPONDING #( keys )
      RESULT DATA(lt_ports).

    DATA(lv_valid_statuses) = VALUE string_table( ( `A` ) ( `D` ) ( `P` ) ( `E` ) ).

    LOOP AT lt_ports INTO DATA(ls_port).
      IF ls_port-HanStatus IS NOT INITIAL
      AND NOT line_exists( lv_valid_statuses[ table_line = ls_port-HanStatus ] ).
        APPEND VALUE #(
          %tky = ls_port-%tky
          %msg = new_message_with_text(
                   severity = if_abap_behv_message=>severity-error
                   text     = |Invalid status '{ ls_port-HanStatus }'. Allowed: A, D, P, E.|
                 )
          %element-HanStatus = if_abap_behv=>mk-on
        ) TO reported-hanport.

        APPEND VALUE #( %tky = ls_port-%tky ) TO failed-hanport.
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

ENDCLASS.



CLASS lcl_event_handler DEFINITION INHERITING FROM cl_abap_behavior_saver.

  PROTECTED SECTION.
    METHODS save_modified REDEFINITION.

ENDCLASS.

CLASS lcl_event_handler IMPLEMENTATION.

  METHOD save_modified.
IF update-hanport IS NOT INITIAL.


      data : lt_ports type table for read result zi_han_port_r\\hanport.
          types :    tt_activated   TYPE TABLE FOR EVENT  ZI_HAN_PORT_R~HanPortActivated.


      " Read full current state for changed instances
      READ ENTITIES OF ZI_HAN_PORT_R IN LOCAL MODE
        ENTITY HanPort
          FIELDS ( HanPortId InstallationId DeviceId
                   BusinessPartner HanStatus
                   ActivatedBy ActivationDttm
                   DeactivatedBy DeactivationDttm )
          WITH CORRESPONDING #( update-hanport )
        RESULT lt_ports.

      " Collect instances where status flipped to Active
      DATA(lt_activated) = VALUE  tt_activated(
        FOR ls IN lt_ports
          WHERE ( HanStatus = 'A' )
            ( HanPortId      = ls-HanPortId
              %param         = VALUE zhan_port_event_param(
                han_port_id      = ls-HanPortId
                installation_id  = ls-InstallationId
                device_id        = ls-DeviceId
                business_partner = ls-BusinessPartner
                old_status       = 'D'
                new_status       = 'A'
                changed_by       = ls-ActivatedBy
                changed_at       = ls-ActivationDttm
              )
            )
      ).

      " Collect instances where status flipped to Deactivated
      DATA(lt_deactivated) = VALUE  tt_activated(
        FOR ls IN lt_ports
          WHERE ( HanStatus = 'D' )
            ( HanPortId      = ls-HanPortId
              %param         = VALUE zhan_port_event_param(
                han_port_id      = ls-HanPortId
                installation_id  = ls-InstallationId
                device_id        = ls-DeviceId
                business_partner = ls-BusinessPartner
                old_status       = 'A'
                new_status       = 'D'
                changed_by       = ls-DeactivatedBy
                changed_at       = ls-DeactivationDttm
              )
            )
      ).

      "-------------------------------------------------------------------
      " Raise events — framework persists these to the event queue
      " and dispatches to subscribers after commit
      "-------------------------------------------------------------------
      IF lt_activated IS NOT INITIAL.
        RAISE ENTITY EVENT ZI_HAN_PORT_R~HanPortActivated
          FROM VALUE #(
            FOR ls_activate IN lt_activated (
              HanPortId = ls_activate-HanPortId
              %param    = ls_activate-%param
            )
          ).
      ENDIF.

      IF lt_deactivated IS NOT INITIAL.
        RAISE ENTITY EVENT ZI_HAN_PORT_R~HanPortDeactivated
          FROM VALUE #(
            FOR ls_deactivate IN lt_deactivated (
              HanPortId = ls_deactivate-HanPortId
              %param    = ls_deactivate-%param
            )
          ).
      ENDIF.

    ENDIF.
   ENDMETHOD.
   endCLASS.
