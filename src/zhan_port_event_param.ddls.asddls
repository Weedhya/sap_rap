@EndUserText.label: 'abstract entity'
define abstract entity zhan_port_event_param
  
{
      han_port_id      : abap.char(20);
  installation_id  : abap.char(20);
  device_id        : abap.char(18);
  business_partner : abap.char(10);
  old_status       : abap.char(1);
  new_status       : abap.char(1);
  changed_by       : abap.char(12);
  changed_at       : abap.dec(15,0);
    
}
