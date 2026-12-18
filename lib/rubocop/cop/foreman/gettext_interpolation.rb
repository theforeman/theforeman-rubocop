# frozen_string_literal: true

module RuboCop
  module Cop
    module Foreman
      # Enforces literal strings in gettext messages so they can be extracted.
      #
      # @example
      #   # bad
      #   _('Invalid value: #{value}')
      #
      #   # good
      #   _('Invalid value: %s') % value
      class GettextInterpolation < Base
        MSG = 'Use a literal string for gettext messages.'

        MESSAGE_ARGUMENTS = {
          _: [0],
          N_: [0],
          s_: [0],
          n_: [0, 1],
          ns_: [0, 1]
        }.freeze

        def on_send(node)
          MESSAGE_ARGUMENTS.fetch(node.method_name, []).each do |index|
            message = node.arguments[index]
            add_offense(message) if interpolated_string?(message)
          end
        end

        private

        def interpolated_string?(node)
          node&.dstr_type? && node.children.any?(&:begin_type?)
        end
      end
    end
  end
end
