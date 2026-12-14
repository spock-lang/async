# frozen_string_literal: true

require "sus/fixtures/async"
require "async/priority_queue"

describe Async::PriorityQueue do
	include Sus::Fixtures::Async::ReactorContext

	it "returns nil immediately on negative timeout instead of raising ArgumentError" do
		queue = Async::PriorityQueue.new
		expect(queue.dequeue(timeout: -0.5)).to be_nil
	end

	it "removes timed-out waiters from the waiting heap so waiting_count does not leak" do
		queue = Async::PriorityQueue.new

		3.times do
			result = queue.dequeue(priority: 10, timeout: 0.002)
			expect(result).to be_nil
		end

		expect(queue.waiting_count).to be == 0
	end
end
