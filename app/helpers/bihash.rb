require_dependency 'util'

class BiHash
	include AttrAccessorWithDefault

	def initialize
		attr_accessor_with_default :a_to_b, {}
		attr_accessor_with_default :b_to_a, {}
	end
	
	def set_a_b(a,b)
		@a_to_b[a] = b
		@b_to_a[b] = a
	end
	
	def get_a(a)
		return @a_to_b[a]
	end
	
	def get_b(b)
		return @b_to_a[b]
	end
	
	def contains_a(a)
		return @a_to_b.key?(a)
	end
	
	def contains_b(b)
		return @b_to_a.key?(b)
	end
	
	def a_each
		return @a_to_b.each
	end
	
	def b_each
		return @b_to_a.each
	end
	
	def clear()
		@a_to_b.clear()
		@b_to_a.clear()
	end

end