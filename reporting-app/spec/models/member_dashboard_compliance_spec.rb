# frozen_string_literal: true

require 'rails_helper'

RSpec.describe MemberDashboardCompliance, type: :model do
  # Build the value object directly with explicit hours; the AR refs and income-gated
  # fields are not exercised by hours_percent_of_requirement, so nil is fine here.
  def build_compliance(total_hours_reported:, target_hours:)
    described_class.new(
      certification: nil,
      certification_case: nil,
      exemption_application_form: nil,
      activity_report_application_form: nil,
      lookback: nil,
      report_status_token: nil,
      latest_determination: nil,
      show_income_summary: false,
      total_hours_reported: total_hours_reported,
      target_hours: target_hours,
      hours_needed: [ (target_hours || 0) - (total_hours_reported || 0), 0 ].max,
      certification_date: nil,
      due_date: nil,
      hours_summary: {},
      exemption_flow_state: described_class::EXEMPTION_NOT_STARTED
    )
  end

  describe '#hours_percent_of_requirement' do
    it 'reports partial progress as a percentage' do
      expect(build_compliance(total_hours_reported: 40, target_hours: 80).hours_percent_of_requirement).to eq(50.0)
    end

    it 'is 0.0 when no hours have been reported' do
      expect(build_compliance(total_hours_reported: 0, target_hours: 80).hours_percent_of_requirement).to eq(0.0)
    end

    it 'is 100.0 when the requirement is exactly met' do
      expect(build_compliance(total_hours_reported: 80, target_hours: 80).hours_percent_of_requirement).to eq(100.0)
    end

    it 'clamps to 100.0 when hours exceed the requirement' do
      expect(build_compliance(total_hours_reported: 120, target_hours: 80).hours_percent_of_requirement).to eq(100.0)
    end

    it 'is 0.0 when the target is zero (avoids divide-by-zero)' do
      expect(build_compliance(total_hours_reported: 10, target_hours: 0).hours_percent_of_requirement).to eq(0.0)
    end

    it 'treats a nil reported total as zero progress' do
      expect(build_compliance(total_hours_reported: nil, target_hours: 80).hours_percent_of_requirement).to eq(0.0)
    end
  end
end
