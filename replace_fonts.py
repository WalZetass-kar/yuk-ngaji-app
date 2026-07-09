import os
import re

for root, dirs, files in os.walk('lib'):
    for file in files:
        if file.endswith('.dart'):
            path = os.path.join(root, file)
            with open(path, 'r') as f:
                content = f.read()
            
            if 'GoogleFonts' in content or 'google_fonts' in content:
                content = re.sub(r"import 'package:google_fonts/google_fonts\.dart';\n?", "", content)
                # Replace GoogleFonts.poppins(...) with TextStyle(fontFamily: 'Poppins', ...)
                # Note: GoogleFonts.poppins() doesn't need a comma if empty, but if there are args, we just prepend fontFamily: 'Poppins', 
                # Better regex:
                content = re.sub(r'GoogleFonts\.poppins\(\)', "TextStyle(fontFamily: 'Poppins')", content)
                content = re.sub(r'GoogleFonts\.poppins\(', "TextStyle(fontFamily: 'Poppins', ", content)
                
                with open(path, 'w') as f:
                    f.write(content)
                print(f"Updated {path}")
