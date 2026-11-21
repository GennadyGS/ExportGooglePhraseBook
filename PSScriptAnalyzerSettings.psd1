@{
    Severity = @('Error', 'Warning')
    ExcludeRules = @(
        # Preserve console output and existing command/protocol entry-point contracts.
        'PSAvoidUsingWriteHost'
        'PSUseShouldProcessForStateChangingFunctions'
        'PSUseSupportsShouldProcess'
        'PSAvoidDefaultValueSwitchParameter'
    )
}
