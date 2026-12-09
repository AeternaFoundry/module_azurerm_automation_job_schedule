variable "automation_job_schedules" {
  description = <<EOT
Map of automation_job_schedules, attributes below
Required:
    - automation_account_name
    - resource_group_name
    - runbook_name
    - schedule_name
Optional:
    - job_schedule_id
    - parameters
    - run_on
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
EOT

  type = map(object({
    automation_account_name = string
    resource_group_name     = string
    runbook_name            = string
    schedule_name           = string
    job_schedule_id         = optional(string)
    parameters              = optional(map(string))
    run_on                  = optional(string)
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.automation_job_schedules : (
        length(v.resource_group_name) <= 90
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) > 90]"
  }
  validation {
    condition = alltrue([
      for k, v in var.automation_job_schedules : (
        !endswith(v.resource_group_name, ".")
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must not end with \".\"]"
  }
  validation {
    condition = alltrue([
      for k, v in var.automation_job_schedules : (
        length(v.resource_group_name) != 0
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) == 0]"
  }
  validation {
    condition = alltrue([
      for k, v in var.automation_job_schedules : (
        can(regex("^[-\\w._()]+$", v.resource_group_name))
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must match ^[-\\w._()]+$]"
  }
  validation {
    condition = alltrue([
      for k, v in var.automation_job_schedules : (
        can(regex("^[0-9a-zA-Z][-0-9a-zA-Z]{4,48}[0-9a-zA-Z]$", v.automation_account_name))
      )
    ])
    error_message = "The account name must start with a letter or number.  The account name can contain letters, numbers, and dashes. The final character must be a letter or a number. The account name length must be from 6 to 50 characters."
  }
  validation {
    condition = alltrue([
      for k, v in var.automation_job_schedules : (
        can(regex("^[0-9a-zA-Z][-_0-9a-zA-Z]{0,62}$", v.runbook_name))
      )
    ])
    error_message = "The name can contain only letters, numbers, underscores and dashes. The name must begin with a letter. The name must be less than 64 characters."
  }
  validation {
    condition = alltrue([
      for k, v in var.automation_job_schedules : (
        can(regex("^[^<>*%&:\\\\?.+/]{0,127}[^<>*%&:\\\\?.+/\\s]$", v.schedule_name))
      )
    ])
    error_message = "The name length must be from 1 to 128 characters. The name cannot contain special characters < > * % & : \\ ? . + / and cannot end with a whitespace character."
  }
  validation {
    condition = alltrue([
      for k, v in var.automation_job_schedules : (
        v.job_schedule_id == null || (can(regex("^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$", v.job_schedule_id)))
      )
    ])
    error_message = "must be a valid UUID"
  }
  # Note: 1 additional provider-side validator is enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

