@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Han port Interface view'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZI_HAN_PORT_R as select from zhan_port
{
     key han_port_id            as HanPortId,

      installation_id        as InstallationId,
      device_id              as DeviceId,
      premises_id            as PremisesId,
      business_partner       as BusinessPartner,

      @Semantics.text: true
      han_status             as HanStatus,

      activation_dttm        as ActivationDttm,
      deactivation_dttm      as DeactivationDttm,
      activated_by           as ActivatedBy,
      deactivated_by         as DeactivatedBy,
      case han_status
    when 'A' then 3
    when 'D' then 1
    when 'P' then 2
    when 'E' then 1
    else          0
  end                    as StatusCriticality,

      @Semantics.user.createdBy: true
      created_by             as CreatedBy,

      @Semantics.systemDateTime.createdAt: true
      created_at             as CreatedAt,

      @Semantics.user.lastChangedBy: true
      last_changed_by        as LastChangedBy,

      @Semantics.systemDateTime.lastChangedAt: true
      last_changed_at        as LastChangedAt,

      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      local_last_changed_at  as LocalLastChangedAt
}
