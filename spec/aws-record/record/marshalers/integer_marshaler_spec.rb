# frozen_string_literal: true

require 'spec_helper'

module Aws
  module Record
    module Marshalers
      describe IntegerMarshaler do
        context 'default settings' do
          before(:each) do
            @marshaler = IntegerMarshaler.new
          end

          describe 'type casting' do
            it 'casts nil and empty strings as nil' do
              expect(@marshaler.type_cast(nil)).to be_nil
              expect(@marshaler.type_cast('')).to be_nil
            end

            it 'casts stringy integers to an integer' do
              expect(@marshaler.type_cast('5')).to eq(5)
            end

            it 'passes through integer values' do
              expect(@marshaler.type_cast(1)).to eq(1)
            end

            it 'casts integral numerics to an integer' do
              expect(@marshaler.type_cast(BigDecimal('2'))).to eq(2)
              expect(@marshaler.type_cast(2.0)).to be_a(Integer)
            end

            it 'does not truncate non-integral numerics' do
              expect(@marshaler.type_cast(BigDecimal('1.5'))).to eq(BigDecimal('1.5'))
              expect(@marshaler.type_cast(1.5)).to eq(1.5)
            end

            it 'does not truncate non-integer strings' do
              expect(@marshaler.type_cast('1.5')).to eq('1.5')
              expect(@marshaler.type_cast('1abc')).to eq('1abc')
              expect(@marshaler.type_cast('abc')).to eq('abc')
            end

            it 'type casts values that do not directly respond to to_i' do
              indirect = Class.new do
                def to_s
                  '5'
                end
              end

              expect(@marshaler.type_cast(indirect.new)).to eq(5)
            end
          end

          describe 'serialization for storage' do
            it 'serializes nil as null' do
              expect(@marshaler.serialize(nil)).to eq(nil)
            end

            it 'serializes integers with the numeric type' do
              expect(@marshaler.serialize(3)).to eq(3)
            end

            it 'serializes integral non-Integer numerics' do
              expect(@marshaler.serialize(BigDecimal('2'))).to eq(2)
              expect(@marshaler.serialize(2.0)).to eq(2)
            end

            it 'raises instead of truncating non-integral numerics' do
              expect { @marshaler.serialize(BigDecimal('1.5')) }.to raise_error(ArgumentError)
              expect { @marshaler.serialize(1.5) }.to raise_error(ArgumentError)
              expect { @marshaler.serialize('1.5') }.to raise_error(ArgumentError)
              expect { @marshaler.serialize('abc') }.to raise_error(ArgumentError)
            end

            it 'raises when type_cast does not return the expected type' do
              impossible = Class.new do
                def to_i
                  'wrong'
                end
              end

              expect {
                @marshaler.serialize(impossible.new)
              }.to raise_error(ArgumentError)
            end
          end
        end
      end
    end
  end
end
