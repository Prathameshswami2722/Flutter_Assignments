import os
import docx
from docx.shared import Inches, Pt, RGBColor
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.enum.table import WD_TABLE_ALIGNMENT
from docx.oxml import OxmlElement, parse_xml
from docx.oxml.ns import nsdecls, qn

def set_cell_background(cell, fill_hex):
    tcPr = cell._tc.get_or_add_tcPr()
    shd = parse_xml(f'<w:shd {nsdecls("w")} w:fill="{fill_hex}"/>')
    tcPr.append(shd)

def set_cell_margins(cell, top=80, bottom=80, left=120, right=120):
    tcPr = cell._tc.get_or_add_tcPr()
    tcMar = OxmlElement('w:tcMar')
    for m, val in [('top', top), ('bottom', bottom), ('left', left), ('right', right)]:
        node = OxmlElement(f'w:{m}')
        node.set(qn('w:w'), str(val))
        node.set(qn('w:type'), 'dxa')
        tcMar.append(node)
    tcPr.append(tcMar)

def add_code_block(doc, code_text):
    tbl = doc.add_table(rows=1, cols=1)
    tbl.alignment = WD_TABLE_ALIGNMENT.CENTER
    cell = tbl.cell(0, 0)
    set_cell_background(cell, "F8F9FA")
    set_cell_margins(cell, 100, 100, 150, 150)
    
    tcPr = cell._tc.get_or_add_tcPr()
    borders = parse_xml(f'''
        <w:tcBorders {nsdecls("w")}>
            <w:top w:val="single" w:sz="4" w:space="0" w:color="E5E7EB"/>
            <w:left w:val="single" w:sz="16" w:space="0" w:color="2563EB"/>
            <w:bottom w:val="single" w:sz="4" w:space="0" w:color="E5E7EB"/>
            <w:right w:val="single" w:sz="4" w:space="0" w:color="E5E7EB"/>
        </w:tcBorders>
    ''')
    tcPr.append(borders)
    
    p = cell.paragraphs[0]
    p.paragraph_format.space_before = Pt(2)
    p.paragraph_format.space_after = Pt(2)
    p.paragraph_format.line_spacing = 1.15
    run = p.add_run(code_text.strip())
    run.font.name = 'Courier New'
    run.font.size = Pt(8.5)
    run.font.color.rgb = RGBColor(0x1F, 0x29, 0x37)

def format_table(tbl, header_bg="1E3A8A"):
    for r_idx, row in enumerate(tbl.rows):
        for c_idx, cell in enumerate(row.cells):
            set_cell_margins(cell, 80, 80, 100, 100)
            p = cell.paragraphs[0]
            p.paragraph_format.space_after = Pt(2)
            p.paragraph_format.line_spacing = 1.1
            if r_idx == 0:
                set_cell_background(cell, header_bg)
                for run in p.runs:
                    run.bold = True
                    run.font.size = Pt(9)
                    run.font.color.rgb = RGBColor(0xFF, 0xFF, 0xFF)
            else:
                set_cell_background(cell, "FFFFFF" if r_idx % 2 != 0 else "F9FAFB")
                for run in p.runs:
                    run.font.size = Pt(8.5)
                    run.font.color.rgb = RGBColor(0x37, 0x41, 0x51)

def generate_expanded_documentation(output_path, image_path):
    doc = docx.Document()
    
    # 1-inch margins
    for section in doc.sections:
        section.top_margin = Inches(1.0)
        section.bottom_margin = Inches(1.0)
        section.left_margin = Inches(1.0)
        section.right_margin = Inches(1.0)
        
        # Header & Footer
        header = section.header
        hp = header.paragraphs[0]
        hp.alignment = WD_ALIGN_PARAGRAPH.RIGHT
        hrun = hp.add_run("Assignment 1: Comprehensive Dart Technical Report")
        hrun.font.name = "Arial"
        hrun.font.size = Pt(8.5)
        hrun.font.color.rgb = RGBColor(0x9C, 0xA3, 0xAF)

    # Base Styles
    normal_style = doc.styles['Normal']
    normal_style.font.name = 'Arial'
    normal_style.font.size = Pt(10)
    normal_style.font.color.rgb = RGBColor(0x37, 0x41, 0x51)
    
    # Title
    tp = doc.add_paragraph()
    tp.paragraph_format.space_before = Pt(0)
    tp.paragraph_format.space_after = Pt(2)
    trun = tp.add_run("Technical Documentation: Library & Media System")
    trun.font.name = "Arial"
    trun.font.size = Pt(20)
    trun.font.bold = True
    trun.font.color.rgb = RGBColor(0x1E, 0x3A, 0x8A)
    
    sp = doc.add_paragraph()
    sp.paragraph_format.space_after = Pt(12)
    srun = sp.add_run("Dart Console Application Architecture & Implementation Analysis | Assignment 1")
    srun.font.name = "Arial"
    srun.font.size = Pt(11.5)
    srun.font.color.rgb = RGBColor(0x4B, 0x55, 0x63)

    # Meta Table
    meta_tbl = doc.add_table(rows=2, cols=2)
    meta_tbl.alignment = WD_TABLE_ALIGNMENT.CENTER
    meta = [
        [("Course", "Flutter & Dart Application Development"), ("Topic", "Object-Oriented Programming (OOP) & Core Dart")],
        [("Environment", "Dart SDK 3.x (Console CLI)"), ("Architecture", "Modular Multi-File Class Structure")]
    ]
    for r_idx, row in enumerate(meta):
        for c_idx, (label, val) in enumerate(row):
            cell = meta_tbl.cell(r_idx, c_idx)
            set_cell_background(cell, "F3F4F6")
            set_cell_margins(cell, 60, 60, 100, 100)
            p = cell.paragraphs[0]
            p.paragraph_format.space_after = Pt(2)
            l_run = p.add_run(f"{label}: ")
            l_run.bold = True
            l_run.font.size = Pt(9)
            v_run = p.add_run(val)
            v_run.font.size = Pt(9)

    doc.add_paragraph().paragraph_format.space_after = Pt(6)

    # Section 1: Executive Summary
    h1 = doc.add_heading("1. Executive Summary & Problem Formulation", level=1)
    h1.style.font.color.rgb = RGBColor(0x1E, 0x3A, 0x8A)
    p = doc.add_paragraph(
        "Modern library systems have evolved beyond physical bookshelves to encompass comprehensive digital ecosystems, "
        "lending both physical print materials and electronic media assets (e-books, audiobooks, research journals). "
        "This project models this dual-media library ecosystem through a clean, modular, and minimal Dart console application. "
        "The project serves as an end-to-end demonstration of core software engineering fundamentals using the Dart programming "
        "language, strictly adhering to object-oriented paradigms, sound type safety, modular decomposition, and clean code principles."
    )
    p.paragraph_format.line_spacing = 1.15
    p.paragraph_format.space_after = Pt(6)

    # Section 2: Dart Fundamentals Deep Dive
    h1 = doc.add_heading("2. Dart Language Fundamentals Deep Dive", level=1)
    h1.style.font.color.rgb = RGBColor(0x1E, 0x3A, 0x8A)
    
    p = doc.add_paragraph(
        "Dart provides a robust foundation for scalable software development. The key language features implemented include:"
    )
    p.paragraph_format.space_after = Pt(4)

    fund_tbl = doc.add_table(rows=6, cols=2)
    fund_tbl.alignment = WD_TABLE_ALIGNMENT.CENTER
    fund_data = [
        ("Language Feature", "Architectural Application in Project"),
        ("Sound Null Safety", "Guarantees compile-time non-nullability (String, int) while safely managing nullable lookups (Patron?) from registry maps."),
        ("Generic Collections", "List<MediaItem> for dynamic catalog storage; Map<String, Patron> for O(1) patron lookups by unique ID."),
        ("OOP Inheritance", "abstract class MediaItem extended by PhysicalBook and DigitalBook with super parameter forwarders."),
        ("Polymorphic Dispatch", "Dynamic dispatch via @override on showDetails() allowing unified iteration over mixed media types."),
        ("Control Structures", "Combination of for (index traversal), while (linear searches), and for-in (collection iterations).")
    ]
    for r_idx, row in enumerate(fund_data):
        for c_idx, text in enumerate(row):
            cell = fund_tbl.cell(r_idx, c_idx)
            cell.paragraphs[0].add_run(text)
    format_table(fund_tbl)
    doc.add_paragraph().paragraph_format.space_after = Pt(6)

    # Section 3: SOLID Design Principles
    h1 = doc.add_heading("3. Software Design & SOLID Principles Applied", level=1)
    h1.style.font.color.rgb = RGBColor(0x1E, 0x3A, 0x8A)
    
    solid_tbl = doc.add_table(rows=6, cols=2)
    solid_tbl.alignment = WD_TABLE_ALIGNMENT.CENTER
    solid_data = [
        ("SOLID Principle", "Project Realization"),
        ("Single Responsibility (SRP)", "MediaItem models resources, Patron models users, LibraryManager handles transactions, and calculateFine computes fees."),
        ("Open / Closed (OCP)", "New media types (e.g. AudioBook) can be added by subclassing MediaItem without modifying existing manager code."),
        ("Liskov Substitution (LSP)", "Any MediaItem subclass can replace the base class in catalog collections without breaking contract guarantees."),
        ("Interface Segregation (ISP)", "Base abstraction exposes only essential contracts (showDetails()) keeping subclasses lean."),
        ("Dependency Inversion (DIP)", "LibraryManager depends on the abstract MediaItem type rather than concrete physical or digital classes.")
    ]
    for r_idx, row in enumerate(solid_data):
        for c_idx, text in enumerate(row):
            cell = solid_tbl.cell(r_idx, c_idx)
            cell.paragraphs[0].add_run(text)
    format_table(solid_tbl, header_bg="2563EB")
    doc.add_paragraph().paragraph_format.space_after = Pt(6)

    # Section 4: Algorithmic Complexity Analysis
    h1 = doc.add_heading("4. Time & Space Complexity Analysis", level=1)
    h1.style.font.color.rgb = RGBColor(0x1E, 0x3A, 0x8A)

    comp_tbl = doc.add_table(rows=8, cols=4)
    comp_tbl.alignment = WD_TABLE_ALIGNMENT.CENTER
    comp_data = [
        ("Operation", "Method", "Time Complexity", "Space Complexity"),
        ("Add Resource", "addMedia()", "O(1) amortized", "O(1)"),
        ("Register Patron", "registerPatron()", "O(1) average", "O(1)"),
        ("Show Catalog", "showCatalog()", "O(N)", "O(1)"),
        ("Checkout Item", "checkoutMedia()", "O(N)", "O(1)"),
        ("Return Item", "returnMedia()", "O(K) where K << N", "O(1)"),
        ("Search Catalog", "filterCatalog()", "O(N * M)", "O(R)"),
        ("Calculate Fine", "calculateFine()", "O(1)", "O(1)")
    ]
    for r_idx, row in enumerate(comp_data):
        for c_idx, text in enumerate(row):
            cell = comp_tbl.cell(r_idx, c_idx)
            cell.paragraphs[0].add_run(text)
    format_table(comp_tbl, header_bg="1E3A8A")
    doc.add_paragraph().paragraph_format.space_after = Pt(6)

    # Section 5: Code Breakdown
    h1 = doc.add_heading("5. Comprehensive Code Breakdown", level=1)
    h1.style.font.color.rgb = RGBColor(0x1E, 0x3A, 0x8A)

    # 5.1 MediaItem
    h2 = doc.add_heading("5.1 Base Abstract Class (media_item.dart)", level=2)
    h2.style.font.color.rgb = RGBColor(0x25, 0x63, 0xEB)
    p = doc.add_paragraph("Defines universal catalog properties and establishes the polymorphic display contract:")
    add_code_block(doc, """abstract class MediaItem {
  String id;
  String title;
  String creator;
  bool isAvailable;

  MediaItem({
    required this.id,
    required this.title,
    required this.creator,
    this.isAvailable = true,
  });

  void showDetails();
}""")

    # 5.2 Subclasses
    h2 = doc.add_heading("5.2 Subclasses: PhysicalBook & DigitalBook", level=2)
    h2.style.font.color.rgb = RGBColor(0x25, 0x63, 0xEB)
    p = doc.add_paragraph("Demonstrates constructor super parameter forwarders and method overriding:")
    add_code_block(doc, """class PhysicalBook extends MediaItem {
  int pageCount;
  String shelfLocation;

  PhysicalBook({
    required super.id,
    required super.title,
    required super.creator,
    required this.pageCount,
    required this.shelfLocation,
    super.isAvailable,
  });

  @override
  void showDetails() {
    String status = isAvailable ? 'Available' : 'Issued';
    print('[Physical Book] ID: $id | "$title" by $creator ($pageCount pages, Shelf: $shelfLocation) - Status: $status');
  }
}

class DigitalBook extends MediaItem {
  String fileFormat;
  double fileSizeMB;

  DigitalBook({
    required super.id,
    required super.title,
    required super.creator,
    required this.fileFormat,
    required this.fileSizeMB,
    super.isAvailable,
  });

  @override
  void showDetails() {
    String status = isAvailable ? 'Available' : 'Issued';
    print('[Digital E-Book] ID: $id | "$title" by $creator ($fileFormat, ${fileSizeMB}MB) - Status: $status');
  }
}""")

    # 5.3 Patron
    h2 = doc.add_heading("5.3 Patron Entity (patron.dart)", level=2)
    h2.style.font.color.rgb = RGBColor(0x25, 0x63, 0xEB)
    add_code_block(doc, """class Patron {
  String patronId;
  String fullName;
  List<MediaItem> activeBorrows = [];

  Patron({
    required this.patronId,
    required this.fullName,
  });

  void displayIssuedItems() {
    print('Issued items for $fullName (ID: $patronId):');
    if (activeBorrows.isEmpty) {
      print('  (No active borrowed items)');
      return;
    }
    for (MediaItem item in activeBorrows) {
      print('  * ${item.title} [${item.id}]');
    }
  }
}""")

    # 5.4 LibraryManager
    h2 = doc.add_heading("5.4 Core Library Manager (library_manager.dart)", level=2)
    h2.style.font.color.rgb = RGBColor(0x25, 0x63, 0xEB)
    add_code_block(doc, """class LibraryManager {
  String branchName;
  List<MediaItem> catalog = [];
  Map<String, Patron> patrons = {};

  LibraryManager(this.branchName);

  void addMedia(MediaItem item) => catalog.add(item);
  void registerPatron(Patron patron) => patrons[patron.patronId] = patron;

  void showCatalog() {
    print('\\n================== $branchName CATALOG ==================');
    if (catalog.isEmpty) return print('Catalog is empty.');
    for (int i = 0; i < catalog.length; i++) {
      catalog[i].showDetails();
    }
  }

  bool checkoutMedia({required String mediaId, required String patronId}) {
    Patron? patron = patrons[patronId];
    if (patron == null) return false;

    MediaItem? targetItem;
    int index = 0;
    while (index < catalog.length) {
      if (catalog[index].id == mediaId) {
        targetItem = catalog[index];
        break;
      }
      index++;
    }

    if (targetItem == null || !targetItem.isAvailable) return false;

    targetItem.isAvailable = false;
    patron.activeBorrows.add(targetItem);
    print('[SUCCESS] ${patron.fullName} borrowed "${targetItem.title}".');
    return true;
  }

  bool returnMedia({required String mediaId, required String patronId}) {
    Patron? patron = patrons[patronId];
    if (patron == null) return false;

    MediaItem? targetItem;
    for (MediaItem item in patron.activeBorrows) {
      if (item.id == mediaId) {
        targetItem = item;
        break;
      }
    }
    if (targetItem == null) return false;

    targetItem.isAvailable = true;
    patron.activeBorrows.remove(targetItem);
    print('[SUCCESS] ${patron.fullName} returned "${targetItem.title}".');
    return true;
  }

  List<MediaItem> filterCatalog(String query) {
    List<MediaItem> matches = [];
    for (MediaItem item in catalog) {
      if (item.title.toLowerCase().contains(query.toLowerCase()) ||
          item.creator.toLowerCase().contains(query.toLowerCase())) {
        matches.add(item);
      }
    }
    return matches;
  }
}""")

    # 5.5 Fine Calculator
    h2 = doc.add_heading("5.5 Fine Calculator (fine_calculator.dart)", level=2)
    h2.style.font.color.rgb = RGBColor(0x25, 0x63, 0xEB)
    add_code_block(doc, """double calculateFine({required int overdueDays, double dailyRate = 2.0}) {
  if (overdueDays <= 0) return 0.0;
  return overdueDays * dailyRate;
}""")

    # Section 6: Edge Case Handling
    h1 = doc.add_heading("6. Edge Case & Exception Handling Matrix", level=1)
    h1.style.font.color.rgb = RGBColor(0x1E, 0x3A, 0x8A)

    edge_tbl = doc.add_table(rows=6, cols=3)
    edge_tbl.alignment = WD_TABLE_ALIGNMENT.CENTER
    edge_data = [
        ("Scenario / Edge Case", "Condition Checked", "Handled Behavior & Result"),
        ("Unregistered Patron", "patrons[patronId] == null", "Logs error; aborts transaction gracefully (returns false)."),
        ("Non-existent Item ID", "targetItem == null", "Logs error message; prevents runtime null errors (returns false)."),
        ("Item Already Issued", "!targetItem.isAvailable", "Logs collision notice; avoids duplicate checkouts (returns false)."),
        ("Returning Unheld Item", "targetItem not in activeBorrows", "Logs error; preserves collection integrity (returns false)."),
        ("Zero/Negative Overdue", "overdueDays <= 0", "Guard condition returns 0.0 with no penalty charged.")
    ]
    for r_idx, row in enumerate(edge_data):
        for c_idx, text in enumerate(row):
            cell = edge_tbl.cell(r_idx, c_idx)
            cell.paragraphs[0].add_run(text)
    format_table(edge_tbl, header_bg="2563EB")
    doc.add_paragraph().paragraph_format.space_after = Pt(6)

    # Section 7: Output & Verification
    h1 = doc.add_heading("7. Console Output & Verification", level=1)
    h1.style.font.color.rgb = RGBColor(0x1E, 0x3A, 0x8A)
    p = doc.add_paragraph("Actual terminal execution result from running dart run lib/main.dart:")
    add_code_block(doc, """================== Apex Knowledge Hub CATALOG ==================
[Physical Book] ID: PB-101 | "The Alchemist" by Paulo Coelho (208 pages, Shelf: Section A, Rack 3) - Status: Available
[Digital E-Book] ID: DB-201 | "Deep Work" by Cal Newport (EPUB, 3.8MB) - Status: Available
[Physical Book] ID: PB-102 | "Atomic Habits" by James Clear (320 pages, Shelf: Section B, Rack 1) - Status: Available

--- CHECKOUT OPERATIONS ---
[SUCCESS] Sophia Martinez borrowed "The Alchemist".
[SUCCESS] Liam Johnson borrowed "Deep Work".
[NOTICE] "The Alchemist" is already issued to someone else.

--- PATRON BORROW STATUS ---
Issued items for Sophia Martinez (ID: P-01):
  * The Alchemist [PB-101]
Issued items for Liam Johnson (ID: P-02):
  * Deep Work [DB-201]

--- SEARCH CATALOG: "Deep" ---
[Digital E-Book] ID: DB-201 | "Deep Work" by Cal Newport (EPUB, 3.8MB) - Status: Issued

--- RETURN & OVERDUE FINE CALCULATION ---
[SUCCESS] Sophia Martinez returned "The Alchemist".
Overdue fine for 5 days: $10.0

================== Apex Knowledge Hub CATALOG ==================
[Physical Book] ID: PB-101 | "The Alchemist" by Paulo Coelho (208 pages, Shelf: Section A, Rack 3) - Status: Available
[Digital E-Book] ID: DB-201 | "Deep Work" by Cal Newport (EPUB, 3.8MB) - Status: Issued
[Physical Book] ID: PB-102 | "Atomic Habits" by James Clear (320 pages, Shelf: Section B, Rack 1) - Status: Available""")

    # Screenshot Section
    if os.path.exists(image_path):
        h2 = doc.add_heading("7.1 Terminal Execution Screenshot", level=2)
        h2.style.font.color.rgb = RGBColor(0x25, 0x63, 0xEB)
        ip = doc.add_paragraph()
        ip.alignment = WD_ALIGN_PARAGRAPH.CENTER
        doc.add_picture(image_path, width=Inches(6.0))
        cap = doc.add_paragraph("Figure 1: Live Terminal Execution of Dart Console Program")
        cap.alignment = WD_ALIGN_PARAGRAPH.CENTER
        cap.runs[0].font.size = Pt(8.5)
        cap.runs[0].font.italic = True
        cap.runs[0].font.color.rgb = RGBColor(0x6B, 0x72, 0x80)

    # Section 8: Conclusion
    h1 = doc.add_heading("8. Conclusion & Production Roadmap", level=1)
    h1.style.font.color.rgb = RGBColor(0x1E, 0x3A, 0x8A)
    p = doc.add_paragraph(
        "This application successfully models a dual-media library management system using clean, modular Dart code. "
        "Future enhancements include integrating SQLite / Hive for persistence, introducing asynchronous Streams for real-time updates, "
        "and implementing an interactive CLI command shell."
    )
    p.paragraph_format.line_spacing = 1.15

    doc.save(output_path)
    print(f"Generated expanded document: {output_path}")

if __name__ == "__main__":
    generate_expanded_documentation(
        "/Users/prathameshswami/Desktop/Flutter 12.00.43 AM/Assignments/DOCUMENTATION.docx",
        "/Users/prathameshswami/Desktop/Flutter 12.00.43 AM/Assignments/assets/screenshot.png"
    )
