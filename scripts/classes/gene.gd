extends Resource
class_name Gene

@export var growth_factor: float

func combine(gene: Gene) -> Gene:
	var output_gene = Gene.new()
	
	output_gene.growth_factor = 0.5 * (growth_factor + gene.growth_factor)
	
	return output_gene

func mutate(mutation_factor: float = 0.2) -> Gene:
	var output_gene = Gene.new()
	
	output_gene.growth_factor = growth_factor * randf_range(-mutation_factor, mutation_factor)
	
	return output_gene
