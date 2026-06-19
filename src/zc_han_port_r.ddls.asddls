@EndUserText.label: 'HAN Port - Projection View (UI)'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.allowExtensions: true
@Search.searchable: true

@UI.headerInfo: {
  typeName:       'HAN Port',
  typeNamePlural: 'HAN Ports',
  title:          { type: #STANDARD, value: 'HanPortId' },
  description:    { type: #STANDARD, value: 'InstallationId' }
}

define root view entity ZC_HAN_PORT_R

  as projection on ZI_HAN_PORT_R
{
      @UI.facet: [
    {
      id:       'HanPortDetails',
      type:     #IDENTIFICATION_REFERENCE,
      label:    'HAN Port Details',
      position: 10
    }
  ]

  -------------------------------------------------------
  -- Key
  -------------------------------------------------------
  @UI: {
    lineItem:       [ { position: 10, label: 'HAN Port ID' } ],
    identification: [ { position: 10, label: 'HAN Port ID' } ],
    selectionField: [ { position: 10 } ]
  }
  @Search.defaultSearchElement: true
  key HanPortId,

  -------------------------------------------------------
  -- Installation & device
  -------------------------------------------------------
  @UI: {
    lineItem:       [ { position: 20, label: 'Installation ID' } ],
    identification: [ { position: 20, label: 'Installation ID' } ],
    selectionField: [ { position: 20 } ]
  }
  @Search.defaultSearchElement: true
  InstallationId,

  @UI: {
    lineItem:       [ { position: 30, label: 'Device / Meter ID' } ],
    identification: [ { position: 30, label: 'Device / Meter ID' } ]
  }
  DeviceId,

  @UI: {
    lineItem:       [ { position: 40, label: 'Premises ID' } ],
    identification: [ { position: 40, label: 'Premises ID' } ]
  }
  PremisesId,

  @UI: {
    lineItem:       [ { position: 50, label: 'Business Partner' } ],
    identification: [ { position: 50, label: 'Business Partner' } ]
  }
  BusinessPartner,

  -------------------------------------------------------
  -- Status with criticality colouring
  -- A=Active(3=Green) D=Deactive(1=Red) P=Pending(2=Orange) E=Error(1=Red)
  -------------------------------------------------------
  @UI: {
    lineItem: [
      { position: 60, label: 'Status', criticality: 'StatusCriticality', criticalityRepresentation: #WITH_ICON },
      { type: #FOR_ACTION, dataAction: 'activate',   label: 'Activate',   position: 70 },
      { type: #FOR_ACTION, dataAction: 'deactivate', label: 'Deactivate', position: 80 }
    ],
    identification: [
      { position: 60, label: 'HAN Status', criticality: 'StatusCriticality', criticalityRepresentation: #WITH_ICON },
      { type: #FOR_ACTION, dataAction: 'activate',   label: 'Activate'   },
      { type: #FOR_ACTION, dataAction: 'deactivate', label: 'Deactivate' }
    ]
  }
  HanStatus,

  -------------------------------------------------------
  -- Virtual field: criticality for status colour
  -------------------------------------------------------
   StatusCriticality,

  -------------------------------------------------------
  -- Timestamps & audit
  -------------------------------------------------------
  @UI: {
    lineItem:       [ { position: 90, label: 'Activated At' } ],
    identification: [ { position: 70, label: 'Activated At' } ]
  }
  ActivationDttm,

  @UI: {
    lineItem:       [ { position: 100, label: 'Deactivated At' } ],
    identification: [ { position: 80, label: 'Deactivated At' } ]
  }
  DeactivationDttm,

  @UI.identification: [ { position: 90, label: 'Activated By' } ]
  ActivatedBy,

  @UI.identification: [ { position: 100, label: 'Deactivated By' } ]
  DeactivatedBy,

  CreatedBy,
  CreatedAt,
  LastChangedBy,
  LastChangedAt,
  LocalLastChangedAt
}
