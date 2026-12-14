# frozen_string_literal: true

require "sus/fixtures/async"
require "async/priority_queue"

describe Async::PriorityQueue do
	include Sus::Fixtures::Async::ReactorContext

	it "does not lose a signaled item when the highest-priority waiter is stopped before resuming" do
		queue = Async::PriorityQueue.new
		received_a = nil
		received_b = nil

		task_a = reactor.async do
			received_a = queue.dequeue(priority: 10)
		end

		task_b = reactor.async do
			received_b = queue.dequeue(priority: 5)
		end

		queue.push(:important_item)
		task_a.stop

		# The item must not be lost: task_b (the remaining live waiter) should receive it
		reactor.with_timeout(0.2) do
			task_b.wait
		end

		expect(received_a).to be_nil
		expect(received_b).to be == :important_item
		expect(queue).to be(:empty?)
	end

	it "re-queues a signaled item when the sole waiter is stopped before resuming" do
		queue = Async::PriorityQueue.new

		task_a = reactor.async do
			queue.dequeue(priority: 10)
		end

		queue.push(:requeued_item)
		task_a.stop

		expect(queue.size).to be == 1
		expect(queue.dequeue(timeout: 0)).to be == :requeued_item
	end
end
