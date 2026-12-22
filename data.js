export const cats=[['porcelain','Porcelain Tiles','porcelain-room'],['clay','Terracotta & Clay','brick'],['wall','Ceramic Wall Tiles','wall-room'],['slab','Large-Format Slabs','slab-room'],['facade','Architectural Facades','facade-room'],['mosaic','Mosaic & Patterned','pattern']];
export const brands=[['Linea Mineral Studio','Italy','marble','Stone-look porcelain and mineral surfaces.'],['Cotta Form Works','Spain','terra','Terracotta profiles and exterior cladding.'],['Forma Surface Lab','Spain','concrete','Neutral floor tile and architectural ceramic.'],['Azul Kiln Studio','Portugal','green','Glazed ceramics and decorative tile.'],['Nord Plane Studio','Germany','charcoal','Large-format slabs and facade panels.'],['Motif Tile Lab','France','pattern','Patterned ceramics for interiors.']];
export const products=[
 ['Calacatta Oro Honed Porcelain','porcelain',0,'Honed','Indoor / Outdoor','60 × 120 cm','R10','10 mm','marble'],
 ['Terracotta Ribbed Facade Tile','clay',1,'Ribbed','Outdoor','20 × 40 cm','Not rated','22 mm','terra'],
 ['Urban Concrete Matte Porcelain','porcelain',2,'Matte','Indoor / Outdoor','80 × 80 cm','R11','11 mm','concrete'],
 ['Zellige Emerald Glazed Ceramic','wall',3,'Glazed','Indoor','10 × 10 cm','Not rated','12 mm','green'],
 ['Ivory Vein Polished Slab','slab',0,'Polished','Indoor','120 × 240 cm','Not rated','12 mm','marble'],
 ['Heritage Sand Pattern Ceramic','mosaic',5,'Matte','Indoor','20 × 20 cm','R9','9 mm','pattern'],
 ['Graphite Ribbed Facade Panel','facade',4,'Ribbed','Outdoor','60 × 120 cm','Not rated','18 mm','charcoal'],
 ['Kiln Red Facing Brick','clay',1,'Natural','Outdoor','20 × 40 cm','Not rated','24 mm','brick'],
 ['Dune Limestone-Effect Tile','porcelain',0,'Honed','Indoor / Outdoor','60 × 120 cm','R10','10 mm','sand'],
 ['Warm Linen Ceramic Wall Tile','wall',2,'Matte','Indoor','30 × 60 cm','Not rated','8 mm','linen'],
 ['Slate Charcoal Wide Slab','slab',4,'Brushed','Indoor','120 × 240 cm','R10','12 mm','charcoal'],
 ['River Blue Glazed Wall Tile','wall',3,'Glazed','Indoor','10 × 10 cm','Not rated','11 mm','blue'],
 ['Sienna Diamond Pattern Tile','mosaic',5,'Matte','Indoor','20 × 20 cm','R9','9 mm','sienna'],
 ['Sandstone Facade Panel','facade',4,'Textured','Outdoor','60 × 120 cm','Not rated','20 mm','sand'],
 ['Warm Ash Matte Porcelain','porcelain',2,'Matte','Indoor / Outdoor','60 × 60 cm','R12','10 mm','ash'],
 ['Fluted Amber Clay Screen','clay',1,'Ribbed','Outdoor','20 × 40 cm','Not rated','28 mm','terra'],
 ['Pearl Grey Large Slab','slab',0,'Honed','Indoor','120 × 240 cm','R9','12 mm','ash'],
 ['Forest Square Mosaic','mosaic',3,'Glazed','Indoor','10 × 10 cm','Not rated','9 mm','green'],
 ['Bronze Ceramic Rainscreen','facade',4,'Textured','Outdoor','60 × 120 cm','Not rated','18 mm','sienna'],
 ['Chalk Ceramic Wall Tile','wall',2,'Matte','Indoor','30 × 60 cm','Not rated','8 mm','linen']
].map(([name,cat,brand,finish,use,size,slip,thickness,img],i)=>({name,cat,brand,finish,use,size,slip,thickness,img,sku:`EX-${String(i+1).padStart(2,'0')}`,country:brands[brand][1]}));
export const services=[
 ['Market Research','Market Demand & Intelligence','Study demand, specifier needs, local requirements and competitor positioning for your material category.',['Demand assessment','Competitor analysis','Regulatory and certification review']],
 ['Market-Entry Strategy','Go-to-Market Planning','Build a practical export roadmap based on market fit, product readiness and the specification cycle.',['Market selection','Pricing and positioning','Channel roadmap']],
 ['Distributor & Partner Search','Local Channel Development','Identify importers, distributors and commercial partners that fit your products and target markets.',['Partner qualification','B2B introductions','Agreement review support']],
 ['Export Pricing','Commercial Pricing Models','Map landed costs, trade margins and specification pricing before approaching a new market.',['Landed cost modelling','Distributor margin models','Tender price scenarios']],
 ['B2B Lead Generation','Specification Outreach','Plan outreach to architecture practices and track opportunities from the first conversation through sampling.',['Targeted firm outreach','Lead qualification','Sample request tracking']]
];
export const cases=[['Ceramic & Tile Facade Launch · GCC','facade-room','Market entry & partner search',['Map target architecture practices','Shortlist regional distributors','Model the specification pipeline']],['Commercial Sanitaryware · Western Europe','wall-room','B2B lead generation',['Map regional specification routes','Identify hospitality and workplace projects','Plan supplier introductions']],['Acoustic & Exterior Surfaces · North America','slab-room','Market research & pricing',['Compare regional distribution channels','Build a landed-cost scenario','Plan sample follow-up']]];
export const plans=[['Founding Brand Pilot','Test the market with a focused launch campaign.','€500–€1,500','One-off pilot example',['Brand profile and one pilot campaign','Up to 20 example product listings','Inquiry and sample request routing','Pilot performance report','Dedicated onboarding contact'],'Apply for Founding Pilot'],['Professional','For brands seeking a steady flow of specification opportunities.','€99–€149','Per month, billed annually (example)',['Expanded brand profile and catalogue hosting','Product and technical file listings','Inquiry and response tracking','CRM matching and reporting','Five team accounts'],'Choose Professional'],['Growth','For manufacturers looking at several new markets.','€249–€399','Per month, billed annually (example)',['Priority matching in target regions','Managed outreach and campaign support','Sample request tracking','Team access and reporting','Specification pipeline reviews','Dedicated account contact'],'Choose Growth']];
