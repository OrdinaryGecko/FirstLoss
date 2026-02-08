# frozen_string_literal: true

module Api
  module V1
    class FnolController < ApplicationController
      def create
        render json: { status: "ok" }
      end
    end
  end
end
