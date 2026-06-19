
CLASS zcl_han_data DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
ENDCLASS.



CLASS zcl_han_data IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.
  TYPES: BEGIN OF ty_han_port,
         han_port_id       TYPE zhan_port-han_port_id,
         installation_id   TYPE zhan_port-installation_id,
         device_id         TYPE zhan_port-device_id,
         premises_id       TYPE zhan_port-premises_id,
         business_partner  TYPE zhan_port-business_partner,
         han_status        TYPE zhan_port-han_status,
       END OF ty_han_port.

  types :  tt_han_port TYPE TABLE OF ty_han_port with default key .

 DATA:

      lt_ports   TYPE TABLE OF zhan_port,
      ls_port    TYPE zhan_port.
*      lv_ts      TYPE dec15.

*" Get current timestamp
*GET TIME STAMP FIELD DATA(lv_now).
*lv_ts = lv_now.

DATA(lv_user) = sy-uname.

" ----- Sample records -----
DATA(lt_seed) = VALUE  tt_han_port(
  ( han_port_id = 'HANP-0001'
    installation_id = 'INST-100001'
    device_id       = 'DEV-SM-001'
    premises_id     = 'PREM-50001'
    business_partner = '1000000001'
    han_status       = 'D' )   "Deactivated

  ( han_port_id = 'HANP-0002'
    installation_id = 'INST-100002'
    device_id       = 'DEV-SM-002'
    premises_id     = 'PREM-50002'
    business_partner = '1000000002'
    han_status       = 'A' )   "Active

  ( han_port_id = 'HANP-0003'
    installation_id = 'INST-100003'
    device_id       = 'DEV-SM-003'
    premises_id     = 'PREM-50003'
    business_partner = '1000000003'
    han_status       = 'D' )   "Deactivated

  ( han_port_id = 'HANP-0004'
    installation_id = 'INST-100004'
    device_id       = 'DEV-SM-004'
    premises_id     = 'PREM-50004'
    business_partner = '1000000004'
    han_status       = 'P' )   "Pending

  ( han_port_id = 'HANP-0005'
    installation_id = 'INST-100005'
    device_id       = 'DEV-SM-005'
    premises_id     = 'PREM-50005'
    business_partner = '1000000005'
    han_status       = 'A' )   "Active

  ( han_port_id = 'HANP-0006'
    installation_id = 'INST-100006'
    device_id       = 'DEV-SM-006'
    premises_id     = 'PREM-50006'
    business_partner = '1000000006'
    han_status       = 'E' )   "Error

  ( han_port_id = 'HANP-0007'
    installation_id = 'INST-100007'
    device_id       = 'DEV-SM-007'
    premises_id     = 'PREM-50007'
    business_partner = '1000000007'
    han_status       = 'D' )   "Deactivated

  ( han_port_id = 'HANP-0008'
    installation_id = 'INST-100008'
    device_id       = 'DEV-SM-008'
    premises_id     = 'PREM-50008'
    business_partner = '1000000008'
    han_status       = 'A' )   "Active
).

" Build full table entries
LOOP AT lt_seed INTO DATA(ls_seed).
  CLEAR ls_port.
  ls_port-han_port_id       = ls_seed-han_port_id.
  ls_port-installation_id   = ls_seed-installation_id.
  ls_port-device_id         = ls_seed-device_id.
  ls_port-premises_id       = ls_seed-premises_id.
  ls_port-business_partner  = ls_seed-business_partner.
  ls_port-han_status        = ls_seed-han_status.
  ls_port-created_by        = lv_user.
*  ls_port-created_at        = lv_ts.
  ls_port-last_changed_by   = lv_user.
*  ls_port-last_changed_at   = lv_ts.
*  ls_port-local_last_changed_at = lv_ts.

  IF ls_seed-han_status = 'A'.
*    ls_port-activation_dttm = lv_ts.
    ls_port-activated_by    = lv_user.
  ELSEIF ls_seed-han_status = 'D'.
*    ls_port-deactivation_dttm = lv_ts.
    ls_port-deactivated_by    = lv_user.
  ENDIF.

  APPEND ls_port TO lt_ports.
ENDLOOP.

" Delete existing entries and insert fresh
DELETE FROM zhan_port.

INSERT zhan_port FROM TABLE @lt_ports.

IF sy-subrc = 0.
  COMMIT WORK.
  out->write( 'Success.' ).
ELSE.
  ROLLBACK WORK.
  out->write( 'Failed' ).
ENDIF.



  ENDMETHOD.
ENDCLASS.
